unit test_termlinks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.term.links;

type
  TTerminalLinkTests = class(TTestCase)
  published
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
    procedure FileSchemeDriveHostStaysVerbatim;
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
    procedure BarePlusStaysVerbatim;
    procedure FileSchemePercent3AStaysVerbatim;
    procedure DrivePercent3AStaysVerbatim;
    procedure BarePercent3AWithLocationStaysVerbatim;
    procedure LowercasePercent3AStaysVerbatim;
    procedure FileSchemePercent3AWithLocationStaysVerbatim;
    procedure FileSchemePercent2FStaysVerbatim;
    procedure DrivePercent2FStaysVerbatim;
    procedure BarePercent2FWithLocationStaysVerbatim;
    procedure LowercasePercent2FStaysVerbatim;
    procedure FileSchemePercent2FWithLocationStaysVerbatim;
    procedure FileSchemePercent23StaysVerbatim;
    procedure DrivePercent23StaysVerbatim;
    procedure BarePercent23WithLocationStaysVerbatim;
    procedure LowercasePercent23StaysVerbatim;
    procedure FileSchemePercent23WithLocationStaysVerbatim;
    procedure FileSchemePercent3FStaysVerbatim;
    procedure DrivePercent3FStaysVerbatim;
    procedure BarePercent3FWithLocationStaysVerbatim;
    procedure LowercasePercent3FStaysVerbatim;
    procedure FileSchemePercent3FWithLocationStaysVerbatim;
    procedure FileSchemePercent00StaysVerbatim;
    procedure DrivePercent00StaysVerbatim;
    procedure BarePercent00WithLocationStaysVerbatim;
    procedure LowercasePercent00StaysVerbatim;
    procedure FileSchemePercent00WithLocationStaysVerbatim;
    procedure FileSchemePercent25StaysVerbatim;
    procedure DrivePercent25StaysVerbatim;
    procedure BarePercent25WithLocationStaysVerbatim;
    procedure LowercasePercent25StaysVerbatim;
    procedure FileSchemePercent25WithLocationStaysVerbatim;
    procedure FileSchemeBarePercentStaysVerbatim;
    procedure DriveBarePercentStaysVerbatim;
    procedure BarePercentWithLocationStaysVerbatim;
    procedure FileSchemePercent41StaysVerbatim;
    procedure LowercasePercent41StaysVerbatim;
    procedure FileSchemePercent41WithLocationStaysVerbatim;
    procedure FileSchemeTrailingPercentStaysVerbatim;
    procedure DriveTrailingPercentStaysVerbatim;
    procedure TrailingPercentWithLocationStaysVerbatim;
    procedure FileSchemeIncompleteHexStaysVerbatim;
    procedure FileSchemeBadHexStaysVerbatim;
    procedure FileSchemeIncompleteHexWithLocationStaysVerbatim;
    procedure FileSchemePercent42StaysVerbatim;
    procedure DrivePercent42StaysVerbatim;
    procedure BarePercent42WithLocationStaysVerbatim;
    procedure LowercasePercent42StaysVerbatim;
    procedure FileSchemePercent42WithLocationStaysVerbatim;
    procedure FileSchemePercent43StaysVerbatim;
    procedure DrivePercent43StaysVerbatim;
    procedure BarePercent43WithLocationStaysVerbatim;
    procedure LowercasePercent43StaysVerbatim;
    procedure FileSchemePercent43WithLocationStaysVerbatim;
    procedure FileSchemePercent44StaysVerbatim;
    procedure DrivePercent44StaysVerbatim;
    procedure BarePercent44WithLocationStaysVerbatim;
    procedure LowercasePercent44StaysVerbatim;
    procedure FileSchemePercent44WithLocationStaysVerbatim;
    procedure FileSchemePercent45StaysVerbatim;
    procedure DrivePercent45StaysVerbatim;
    procedure BarePercent45WithLocationStaysVerbatim;
    procedure LowercasePercent45StaysVerbatim;
    procedure FileSchemePercent45WithLocationStaysVerbatim;
    procedure FileSchemePercent46StaysVerbatim;
    procedure DrivePercent46StaysVerbatim;
    procedure BarePercent46WithLocationStaysVerbatim;
    procedure LowercasePercent46StaysVerbatim;
    procedure FileSchemePercent46WithLocationStaysVerbatim;
    procedure FileSchemePercent47StaysVerbatim;
    procedure DrivePercent47StaysVerbatim;
    procedure BarePercent47WithLocationStaysVerbatim;
    procedure LowercasePercent47StaysVerbatim;
    procedure FileSchemePercent47WithLocationStaysVerbatim;
    procedure FileSchemePercent48StaysVerbatim;
    procedure DrivePercent48StaysVerbatim;
    procedure BarePercent48WithLocationStaysVerbatim;
    procedure LowercasePercent48StaysVerbatim;
    procedure FileSchemePercent48WithLocationStaysVerbatim;
    procedure FileSchemePercent49StaysVerbatim;
    procedure DrivePercent49StaysVerbatim;
    procedure BarePercent49WithLocationStaysVerbatim;
    procedure LowercasePercent49StaysVerbatim;
    procedure FileSchemePercent49WithLocationStaysVerbatim;
    procedure FileSchemePercent4AStaysVerbatim;
    procedure DrivePercent4AStaysVerbatim;
    procedure BarePercent4AWithLocationStaysVerbatim;
    procedure LowercasePercent4AStaysVerbatim;
    procedure FileSchemePercent4AWithLocationStaysVerbatim;
    procedure FileSchemePercent4BStaysVerbatim;
    procedure DrivePercent4BStaysVerbatim;
    procedure BarePercent4BWithLocationStaysVerbatim;
    procedure LowercasePercent4BStaysVerbatim;
    procedure FileSchemePercent4BWithLocationStaysVerbatim;
    procedure FileSchemePercent4CStaysVerbatim;
    procedure DrivePercent4CStaysVerbatim;
    procedure BarePercent4CWithLocationStaysVerbatim;
    procedure LowercasePercent4CStaysVerbatim;
    procedure FileSchemePercent4CWithLocationStaysVerbatim;
    procedure FileSchemePercent4DStaysVerbatim;
    procedure DrivePercent4DStaysVerbatim;
    procedure BarePercent4DWithLocationStaysVerbatim;
    procedure LowercasePercent4DStaysVerbatim;
    procedure FileSchemePercent4DWithLocationStaysVerbatim;
    procedure FileSchemePercent4EStaysVerbatim;
    procedure DrivePercent4EStaysVerbatim;
    procedure BarePercent4EWithLocationStaysVerbatim;
    procedure LowercasePercent4EStaysVerbatim;
    procedure FileSchemePercent4EWithLocationStaysVerbatim;
    procedure FileSchemePercent4FStaysVerbatim;
    procedure DrivePercent4FStaysVerbatim;
    procedure BarePercent4FWithLocationStaysVerbatim;
    procedure LowercasePercent4FStaysVerbatim;
    procedure FileSchemePercent4FWithLocationStaysVerbatim;
    procedure FileSchemePercent50StaysVerbatim;
    procedure DrivePercent50StaysVerbatim;
    procedure BarePercent50WithLocationStaysVerbatim;
    procedure LowercasePercent50StaysVerbatim;
    procedure FileSchemePercent50WithLocationStaysVerbatim;
    procedure FileSchemePercent51StaysVerbatim;
    procedure DrivePercent51StaysVerbatim;
    procedure BarePercent51WithLocationStaysVerbatim;
    procedure LowercasePercent51StaysVerbatim;
    procedure FileSchemePercent51WithLocationStaysVerbatim;
    procedure FileSchemePercent52StaysVerbatim;
    procedure DrivePercent52StaysVerbatim;
    procedure BarePercent52WithLocationStaysVerbatim;
    procedure LowercasePercent52StaysVerbatim;
    procedure FileSchemePercent52WithLocationStaysVerbatim;
    procedure FileSchemePercent53StaysVerbatim;
    procedure DrivePercent53StaysVerbatim;
    procedure BarePercent53WithLocationStaysVerbatim;
    procedure LowercasePercent53StaysVerbatim;
    procedure FileSchemePercent53WithLocationStaysVerbatim;
    procedure FileSchemePercent54StaysVerbatim;
    procedure DrivePercent54StaysVerbatim;
    procedure BarePercent54WithLocationStaysVerbatim;
    procedure LowercasePercent54StaysVerbatim;
    procedure FileSchemePercent54WithLocationStaysVerbatim;
    procedure FileSchemePercent55StaysVerbatim;
    procedure DrivePercent55StaysVerbatim;
    procedure BarePercent55WithLocationStaysVerbatim;
    procedure LowercasePercent55StaysVerbatim;
    procedure FileSchemePercent55WithLocationStaysVerbatim;
    procedure FileSchemePercent56StaysVerbatim;
    procedure DrivePercent56StaysVerbatim;
    procedure BarePercent56WithLocationStaysVerbatim;
    procedure LowercasePercent56StaysVerbatim;
    procedure FileSchemePercent56WithLocationStaysVerbatim;
    procedure FileSchemePercent57StaysVerbatim;
    procedure DrivePercent57StaysVerbatim;
    procedure BarePercent57WithLocationStaysVerbatim;
    procedure LowercasePercent57StaysVerbatim;
    procedure FileSchemePercent57WithLocationStaysVerbatim;
    procedure FileSchemePercent58StaysVerbatim;
    procedure DrivePercent58StaysVerbatim;
    procedure BarePercent58WithLocationStaysVerbatim;
    procedure LowercasePercent58StaysVerbatim;
    procedure FileSchemePercent58WithLocationStaysVerbatim;
    procedure FileSchemePercent59StaysVerbatim;
    procedure DrivePercent59StaysVerbatim;
    procedure BarePercent59WithLocationStaysVerbatim;
    procedure LowercasePercent59StaysVerbatim;
    procedure FileSchemePercent59WithLocationStaysVerbatim;
    procedure FileSchemePercent5AStaysVerbatim;
    procedure DrivePercent5AStaysVerbatim;
    procedure BarePercent5AWithLocationStaysVerbatim;
    procedure LowercasePercent5AStaysVerbatim;
    procedure FileSchemePercent5AWithLocationStaysVerbatim;
    procedure FileSchemePercent5BStaysVerbatim;
    procedure DrivePercent5BStaysVerbatim;
    procedure BarePercent5BWithLocationStaysVerbatim;
    procedure LowercasePercent5BStaysVerbatim;
    procedure FileSchemePercent5BWithLocationStaysVerbatim;
    procedure FileSchemePercent5CStaysVerbatim;
    procedure DrivePercent5CStaysVerbatim;
    procedure BarePercent5CWithLocationStaysVerbatim;
    procedure LowercasePercent5CStaysVerbatim;
    procedure FileSchemePercent5CWithLocationStaysVerbatim;
    procedure FileSchemePercent5DStaysVerbatim;
    procedure DrivePercent5DStaysVerbatim;
    procedure BarePercent5DWithLocationStaysVerbatim;
    procedure LowercasePercent5DStaysVerbatim;
    procedure FileSchemePercent5DWithLocationStaysVerbatim;
    procedure FileSchemePercent5EStaysVerbatim;
    procedure DrivePercent5EStaysVerbatim;
    procedure BarePercent5EWithLocationStaysVerbatim;
    procedure LowercasePercent5EStaysVerbatim;
    procedure FileSchemePercent5EWithLocationStaysVerbatim;
    procedure FileSchemePercent60StaysVerbatim;
    procedure DrivePercent60StaysVerbatim;
    procedure BarePercent60WithLocationStaysVerbatim;
    procedure DrivePercent60WithLocationStaysVerbatim;
    procedure FileSchemePercent60WithLocationStaysVerbatim;
    procedure DrivePercent61StaysVerbatim;
    procedure BarePercent61WithLocationStaysVerbatim;
    procedure FileSchemePercent61WithLocationStaysVerbatim;
    procedure DrivePercent62StaysVerbatim;
    procedure BarePercent62WithLocationStaysVerbatim;
    procedure FileSchemePercent62WithLocationStaysVerbatim;
    procedure DrivePercent63StaysVerbatim;
    procedure BarePercent63WithLocationStaysVerbatim;
    procedure FileSchemePercent63WithLocationStaysVerbatim;
    procedure DrivePercent64StaysVerbatim;
    procedure BarePercent64WithLocationStaysVerbatim;
    procedure FileSchemePercent64WithLocationStaysVerbatim;
    procedure DrivePercent65StaysVerbatim;
    procedure BarePercent65WithLocationStaysVerbatim;
    procedure FileSchemePercent65WithLocationStaysVerbatim;
    procedure DrivePercent66StaysVerbatim;
    procedure BarePercent66WithLocationStaysVerbatim;
    procedure FileSchemePercent66WithLocationStaysVerbatim;
    procedure DrivePercent67StaysVerbatim;
    procedure BarePercent67WithLocationStaysVerbatim;
    procedure FileSchemePercent67WithLocationStaysVerbatim;
    procedure DrivePercent68StaysVerbatim;
    procedure BarePercent68WithLocationStaysVerbatim;
    procedure FileSchemePercent68WithLocationStaysVerbatim;
    procedure DrivePercent69StaysVerbatim;
    procedure BarePercent69WithLocationStaysVerbatim;
    procedure FileSchemePercent69WithLocationStaysVerbatim;
    procedure DrivePercent6AStaysVerbatim;
    procedure BarePercent6AWithLocationStaysVerbatim;
    procedure FileSchemePercent6AWithLocationStaysVerbatim;
    procedure DrivePercent6BStaysVerbatim;
    procedure BarePercent6BWithLocationStaysVerbatim;
    procedure FileSchemePercent6BWithLocationStaysVerbatim;
    procedure DrivePercent6CStaysVerbatim;
    procedure BarePercent6CWithLocationStaysVerbatim;
    procedure FileSchemePercent6CWithLocationStaysVerbatim;
    procedure DrivePercent6DStaysVerbatim;
    procedure BarePercent6DWithLocationStaysVerbatim;
    procedure FileSchemePercent6DWithLocationStaysVerbatim;
    procedure DrivePercent6EStaysVerbatim;
    procedure BarePercent6EWithLocationStaysVerbatim;
    procedure FileSchemePercent6EWithLocationStaysVerbatim;
    procedure DrivePercent6FStaysVerbatim;
    procedure BarePercent6FWithLocationStaysVerbatim;
    procedure FileSchemePercent6FWithLocationStaysVerbatim;
    procedure DrivePercent70StaysVerbatim;
    procedure BarePercent70WithLocationStaysVerbatim;
    procedure FileSchemePercent70WithLocationStaysVerbatim;
    procedure DrivePercent71StaysVerbatim;
    procedure BarePercent71WithLocationStaysVerbatim;
    procedure FileSchemePercent71WithLocationStaysVerbatim;
    procedure DrivePercent72StaysVerbatim;
    procedure BarePercent72WithLocationStaysVerbatim;
    procedure FileSchemePercent72WithLocationStaysVerbatim;
    procedure DrivePercent73StaysVerbatim;
    procedure BarePercent73WithLocationStaysVerbatim;
    procedure FileSchemePercent73WithLocationStaysVerbatim;
    procedure DrivePercent74StaysVerbatim;
    procedure BarePercent74WithLocationStaysVerbatim;
    procedure FileSchemePercent74WithLocationStaysVerbatim;
    procedure DrivePercent75StaysVerbatim;
    procedure BarePercent75WithLocationStaysVerbatim;
    procedure FileSchemePercent75WithLocationStaysVerbatim;
    procedure DrivePercent76StaysVerbatim;
    procedure BarePercent76WithLocationStaysVerbatim;
    procedure FileSchemePercent76WithLocationStaysVerbatim;
    procedure DrivePercent77StaysVerbatim;
    procedure BarePercent77WithLocationStaysVerbatim;
    procedure FileSchemePercent77WithLocationStaysVerbatim;
    procedure DrivePercent78StaysVerbatim;
    procedure BarePercent78WithLocationStaysVerbatim;
    procedure FileSchemePercent78WithLocationStaysVerbatim;
    procedure DrivePercent79StaysVerbatim;
    procedure BarePercent79WithLocationStaysVerbatim;
    procedure FileSchemePercent79WithLocationStaysVerbatim;
    procedure DrivePercent7AStaysVerbatim;
    procedure BarePercent7AWithLocationStaysVerbatim;
    procedure FileSchemePercent7AWithLocationStaysVerbatim;
    procedure DrivePercent7BStaysVerbatim;
    procedure BarePercent7BWithLocationStaysVerbatim;
    procedure FileSchemePercent7BWithLocationStaysVerbatim;
    procedure DrivePercent7CStaysVerbatim;
    procedure BarePercent7CWithLocationStaysVerbatim;
    procedure FileSchemePercent7CWithLocationStaysVerbatim;
    procedure DrivePercent7DStaysVerbatim;
    procedure BarePercent7DWithLocationStaysVerbatim;
    procedure FileSchemePercent7DWithLocationStaysVerbatim;
    procedure FileSchemePercent7FStaysVerbatim;
    procedure DrivePercent7FStaysVerbatim;
    procedure BarePercent7FWithLocationStaysVerbatim;
    procedure FileSchemePercent7FWithLocationStaysVerbatim;
    procedure FileSchemePercent80StaysVerbatim;
    procedure DrivePercent80StaysVerbatim;
    procedure BarePercent80WithLocationStaysVerbatim;
    procedure FileSchemePercent80WithLocationStaysVerbatim;
    procedure FileSchemePercent81StaysVerbatim;
    procedure DrivePercent81StaysVerbatim;
    procedure BarePercent81WithLocationStaysVerbatim;
    procedure FileSchemePercent81WithLocationStaysVerbatim;
    procedure FileSchemePercent82StaysVerbatim;
    procedure DrivePercent82StaysVerbatim;
    procedure BarePercent82WithLocationStaysVerbatim;
    procedure FileSchemePercent82WithLocationStaysVerbatim;
    procedure FileSchemePercent83StaysVerbatim;
    procedure DrivePercent83StaysVerbatim;
    procedure BarePercent83WithLocationStaysVerbatim;
    procedure FileSchemePercent83WithLocationStaysVerbatim;
    procedure FileSchemePercent84StaysVerbatim;
    procedure DrivePercent84StaysVerbatim;
    procedure BarePercent84WithLocationStaysVerbatim;
    procedure FileSchemePercent84WithLocationStaysVerbatim;
    procedure FileSchemePercent85StaysVerbatim;
    procedure DrivePercent85StaysVerbatim;
    procedure BarePercent85WithLocationStaysVerbatim;
    procedure FileSchemePercent85WithLocationStaysVerbatim;
    procedure FileSchemePercent86StaysVerbatim;
    procedure DrivePercent86StaysVerbatim;
    procedure BarePercent86WithLocationStaysVerbatim;
    procedure FileSchemePercent86WithLocationStaysVerbatim;
    procedure FileSchemePercent87StaysVerbatim;
    procedure DrivePercent87StaysVerbatim;
    procedure BarePercent87WithLocationStaysVerbatim;
    procedure FileSchemePercent87WithLocationStaysVerbatim;
    procedure FileSchemePercent88StaysVerbatim;
    procedure DrivePercent88StaysVerbatim;
    procedure BarePercent88WithLocationStaysVerbatim;
    procedure FileSchemePercent88WithLocationStaysVerbatim;
    procedure FileSchemePercent89StaysVerbatim;
    procedure DrivePercent89StaysVerbatim;
    procedure BarePercent89WithLocationStaysVerbatim;
    procedure FileSchemePercent89WithLocationStaysVerbatim;
    procedure FileSchemePercent8AStaysVerbatim;
    procedure DrivePercent8AStaysVerbatim;
    procedure BarePercent8AWithLocationStaysVerbatim;
    procedure FileSchemePercent8AWithLocationStaysVerbatim;
    procedure FileSchemePercent8BStaysVerbatim;
    procedure DrivePercent8BStaysVerbatim;
    procedure BarePercent8BWithLocationStaysVerbatim;
    procedure FileSchemePercent8BWithLocationStaysVerbatim;
    procedure FileSchemePercent8CStaysVerbatim;
    procedure DrivePercent8CStaysVerbatim;
    procedure BarePercent8CWithLocationStaysVerbatim;
    procedure FileSchemePercent8CWithLocationStaysVerbatim;
    procedure FileSchemePercent8DStaysVerbatim;
    procedure DrivePercent8DStaysVerbatim;
    procedure BarePercent8DWithLocationStaysVerbatim;
    procedure FileSchemePercent8DWithLocationStaysVerbatim;
    procedure FileSchemePercent8EStaysVerbatim;
    procedure DrivePercent8EStaysVerbatim;
    procedure BarePercent8EWithLocationStaysVerbatim;
    procedure FileSchemePercent8EWithLocationStaysVerbatim;
    procedure FileSchemePercent8FStaysVerbatim;
    procedure DrivePercent8FStaysVerbatim;
    procedure BarePercent8FWithLocationStaysVerbatim;
    procedure FileSchemePercent8FWithLocationStaysVerbatim;
    procedure FileSchemePercent90StaysVerbatim;
    procedure DrivePercent90StaysVerbatim;
    procedure BarePercent90WithLocationStaysVerbatim;
    procedure FileSchemePercent90WithLocationStaysVerbatim;
    procedure FileSchemePercent91StaysVerbatim;
    procedure DrivePercent91StaysVerbatim;
    procedure BarePercent91WithLocationStaysVerbatim;
    procedure FileSchemePercent91WithLocationStaysVerbatim;
    procedure FileSchemePercent92StaysVerbatim;
    procedure DrivePercent92StaysVerbatim;
    procedure BarePercent92WithLocationStaysVerbatim;
    procedure FileSchemePercent92WithLocationStaysVerbatim;
    procedure FileSchemePercent93StaysVerbatim;
    procedure DrivePercent93StaysVerbatim;
    procedure BarePercent93WithLocationStaysVerbatim;
    procedure FileSchemePercent93WithLocationStaysVerbatim;
    procedure FileSchemePercent94StaysVerbatim;
    procedure DrivePercent94StaysVerbatim;
    procedure BarePercent94WithLocationStaysVerbatim;
    procedure FileSchemePercent94WithLocationStaysVerbatim;
    procedure FileSchemePercent95StaysVerbatim;
    procedure DrivePercent95StaysVerbatim;
    procedure BarePercent95WithLocationStaysVerbatim;
    procedure FileSchemePercent95WithLocationStaysVerbatim;
    procedure FileSchemePercent96StaysVerbatim;
    procedure DrivePercent96StaysVerbatim;
    procedure BarePercent96WithLocationStaysVerbatim;
    procedure FileSchemePercent96WithLocationStaysVerbatim;
    procedure FileSchemePercent97StaysVerbatim;
    procedure DrivePercent97StaysVerbatim;
    procedure BarePercent97WithLocationStaysVerbatim;
    procedure FileSchemePercent97WithLocationStaysVerbatim;
    procedure FileSchemePercent98StaysVerbatim;
    procedure DrivePercent98StaysVerbatim;
    procedure BarePercent98WithLocationStaysVerbatim;
    procedure FileSchemePercent98WithLocationStaysVerbatim;
    procedure FileSchemePercent99StaysVerbatim;
    procedure DrivePercent99StaysVerbatim;
    procedure BarePercent99WithLocationStaysVerbatim;
    procedure FileSchemePercent99WithLocationStaysVerbatim;
    procedure FileSchemePercent9AStaysVerbatim;
    procedure DrivePercent9AStaysVerbatim;
    procedure BarePercent9AWithLocationStaysVerbatim;
    procedure FileSchemePercent9AWithLocationStaysVerbatim;
    procedure FileSchemePercent9BStaysVerbatim;
    procedure DrivePercent9BStaysVerbatim;
    procedure BarePercent9BWithLocationStaysVerbatim;
    procedure FileSchemePercent9BWithLocationStaysVerbatim;
    procedure FileSchemePercent9CStaysVerbatim;
    procedure DrivePercent9CStaysVerbatim;
    procedure BarePercent9CWithLocationStaysVerbatim;
    procedure FileSchemePercent9CWithLocationStaysVerbatim;
    procedure FileSchemePercent9DStaysVerbatim;
    procedure DrivePercent9DStaysVerbatim;
    procedure BarePercent9DWithLocationStaysVerbatim;
    procedure FileSchemePercent9DWithLocationStaysVerbatim;
    procedure FileSchemePercent9EStaysVerbatim;
    procedure DrivePercent9EStaysVerbatim;
    procedure BarePercent9EWithLocationStaysVerbatim;
    procedure FileSchemePercent9EWithLocationStaysVerbatim;
    procedure FileSchemePercent9FStaysVerbatim;
    procedure DrivePercent9FStaysVerbatim;
    procedure BarePercent9FWithLocationStaysVerbatim;
    procedure FileSchemePercent9FWithLocationStaysVerbatim;
    procedure FileSchemePercentA0StaysVerbatim;
    procedure DrivePercentA0StaysVerbatim;
    procedure BarePercentA0WithLocationStaysVerbatim;
    procedure FileSchemePercentA0WithLocationStaysVerbatim;
    procedure FileSchemePercentA1StaysVerbatim;
    procedure DrivePercentA1StaysVerbatim;
    procedure BarePercentA1WithLocationStaysVerbatim;
    procedure FileSchemePercentA1WithLocationStaysVerbatim;
    procedure FileSchemePercentA2StaysVerbatim;
    procedure DrivePercentA2StaysVerbatim;
    procedure BarePercentA2WithLocationStaysVerbatim;
    procedure FileSchemePercentA2WithLocationStaysVerbatim;
    procedure FileSchemePercentA3StaysVerbatim;
    procedure DrivePercentA3StaysVerbatim;
    procedure BarePercentA3WithLocationStaysVerbatim;
    procedure FileSchemePercentA3WithLocationStaysVerbatim;
    procedure FileSchemePercentA4StaysVerbatim;
    procedure DrivePercentA4StaysVerbatim;
    procedure BarePercentA4WithLocationStaysVerbatim;
    procedure FileSchemePercentA4WithLocationStaysVerbatim;
    procedure FileSchemePercentA5StaysVerbatim;
    procedure DrivePercentA5StaysVerbatim;
    procedure BarePercentA5WithLocationStaysVerbatim;
    procedure FileSchemePercentA5WithLocationStaysVerbatim;
    procedure FileSchemePercentA6StaysVerbatim;
    procedure DrivePercentA6StaysVerbatim;
    procedure BarePercentA6WithLocationStaysVerbatim;
    procedure FileSchemePercentA6WithLocationStaysVerbatim;
    procedure FileSchemePercentA7StaysVerbatim;
    procedure DrivePercentA7StaysVerbatim;
    procedure BarePercentA7WithLocationStaysVerbatim;
    procedure FileSchemePercentA7WithLocationStaysVerbatim;
    procedure FileSchemePercentA8StaysVerbatim;
    procedure DrivePercentA8StaysVerbatim;
    procedure BarePercentA8WithLocationStaysVerbatim;
    procedure FileSchemePercentA8WithLocationStaysVerbatim;
    procedure FileSchemePercentA9StaysVerbatim;
    procedure DrivePercentA9StaysVerbatim;
    procedure BarePercentA9WithLocationStaysVerbatim;
    procedure FileSchemePercentA9WithLocationStaysVerbatim;
    procedure FileSchemePercentAAStaysVerbatim;
    procedure DrivePercentAAStaysVerbatim;
    procedure BarePercentAAWithLocationStaysVerbatim;
    procedure FileSchemePercentAAWithLocationStaysVerbatim;
    procedure FileSchemePercentABStaysVerbatim;
    procedure DrivePercentABStaysVerbatim;
    procedure BarePercentABWithLocationStaysVerbatim;
    procedure FileSchemePercentABWithLocationStaysVerbatim;
    procedure FileSchemePercentACStaysVerbatim;
    procedure DrivePercentACStaysVerbatim;
    procedure BarePercentACWithLocationStaysVerbatim;
    procedure FileSchemePercentACWithLocationStaysVerbatim;
    procedure FileSchemePercentADStaysVerbatim;
    procedure DrivePercentADStaysVerbatim;
    procedure BarePercentADWithLocationStaysVerbatim;
    procedure FileSchemePercentADWithLocationStaysVerbatim;
    procedure FileSchemePercentAEStaysVerbatim;
    procedure DrivePercentAEStaysVerbatim;
    procedure BarePercentAEWithLocationStaysVerbatim;
    procedure FileSchemePercentAEWithLocationStaysVerbatim;
    procedure FileSchemePercentAFStaysVerbatim;
    procedure DrivePercentAFStaysVerbatim;
    procedure BarePercentAFWithLocationStaysVerbatim;
    procedure FileSchemePercentAFWithLocationStaysVerbatim;
    procedure FileSchemePercentB0StaysVerbatim;
    procedure DrivePercentB0StaysVerbatim;
    procedure BarePercentB0WithLocationStaysVerbatim;
    procedure FileSchemePercentB0WithLocationStaysVerbatim;
    procedure FileSchemePercentB1StaysVerbatim;
    procedure DrivePercentB1StaysVerbatim;
    procedure BarePercentB1WithLocationStaysVerbatim;
    procedure FileSchemePercentB1WithLocationStaysVerbatim;
    procedure FileSchemePercentB2StaysVerbatim;
    procedure DrivePercentB2StaysVerbatim;
    procedure BarePercentB2WithLocationStaysVerbatim;
    procedure FileSchemePercentB2WithLocationStaysVerbatim;
    procedure FileSchemePercentB3StaysVerbatim;
    procedure DrivePercentB3StaysVerbatim;
    procedure BarePercentB3WithLocationStaysVerbatim;
    procedure FileSchemePercentB3WithLocationStaysVerbatim;
    procedure FileSchemePercentB4StaysVerbatim;
    procedure DrivePercentB4StaysVerbatim;
    procedure BarePercentB4WithLocationStaysVerbatim;
    procedure FileSchemePercentB4WithLocationStaysVerbatim;
    procedure FileSchemePercentB5StaysVerbatim;
    procedure DrivePercentB5StaysVerbatim;
    procedure BarePercentB5WithLocationStaysVerbatim;
    procedure FileSchemePercentB5WithLocationStaysVerbatim;
    procedure FileSchemePercentB6StaysVerbatim;
    procedure DrivePercentB6StaysVerbatim;
    procedure BarePercentB6WithLocationStaysVerbatim;
    procedure FileSchemePercentB6WithLocationStaysVerbatim;
    procedure FileSchemePercentB7StaysVerbatim;
    procedure DrivePercentB7StaysVerbatim;
    procedure BarePercentB7WithLocationStaysVerbatim;
    procedure FileSchemePercentB7WithLocationStaysVerbatim;
    procedure FileSchemePercentB8StaysVerbatim;
    procedure DrivePercentB8StaysVerbatim;
    procedure BarePercentB8WithLocationStaysVerbatim;
    procedure FileSchemePercentB8WithLocationStaysVerbatim;
    procedure FileSchemePercentB9StaysVerbatim;
    procedure DrivePercentB9StaysVerbatim;
    procedure BarePercentB9WithLocationStaysVerbatim;
    procedure FileSchemePercentB9WithLocationStaysVerbatim;
    procedure FileSchemePercentBAStaysVerbatim;
    procedure DrivePercentBAStaysVerbatim;
    procedure BarePercentBAWithLocationStaysVerbatim;
    procedure FileSchemePercentBAWithLocationStaysVerbatim;
    procedure FileSchemePercentBBStaysVerbatim;
    procedure DrivePercentBBStaysVerbatim;
    procedure BarePercentBBWithLocationStaysVerbatim;
    procedure FileSchemePercentBBWithLocationStaysVerbatim;
    procedure FileSchemePercentBCStaysVerbatim;
    procedure DrivePercentBCStaysVerbatim;
    procedure BarePercentBCWithLocationStaysVerbatim;
    procedure FileSchemePercentBCWithLocationStaysVerbatim;
    procedure FileSchemePercentBDStaysVerbatim;
    procedure DrivePercentBDStaysVerbatim;
    procedure BarePercentBDWithLocationStaysVerbatim;
    procedure FileSchemePercentBDWithLocationStaysVerbatim;
    procedure FileSchemePercentBEStaysVerbatim;
    procedure DrivePercentBEStaysVerbatim;
    procedure BarePercentBEWithLocationStaysVerbatim;
    procedure FileSchemePercentBEWithLocationStaysVerbatim;
    procedure FileSchemePercentBFStaysVerbatim;
    procedure DrivePercentBFStaysVerbatim;
    procedure BarePercentBFWithLocationStaysVerbatim;
    procedure FileSchemePercentBFWithLocationStaysVerbatim;
    procedure FileSchemePercentC0StaysVerbatim;
    procedure DrivePercentC0StaysVerbatim;
    procedure BarePercentC0WithLocationStaysVerbatim;
    procedure FileSchemePercentC0WithLocationStaysVerbatim;
    procedure FileSchemePercentC1StaysVerbatim;
    procedure DrivePercentC1StaysVerbatim;
    procedure BarePercentC1WithLocationStaysVerbatim;
    procedure FileSchemePercentC1WithLocationStaysVerbatim;
    procedure FileSchemePercentC2StaysVerbatim;
    procedure DrivePercentC2StaysVerbatim;
    procedure BarePercentC2WithLocationStaysVerbatim;
    procedure FileSchemePercentC2WithLocationStaysVerbatim;
    procedure FileSchemePercentC3StaysVerbatim;
    procedure DrivePercentC3StaysVerbatim;
    procedure BarePercentC3WithLocationStaysVerbatim;
    procedure FileSchemePercentC3WithLocationStaysVerbatim;
    procedure FileSchemePercentC4StaysVerbatim;
    procedure DrivePercentC4StaysVerbatim;
    procedure BarePercentC4WithLocationStaysVerbatim;
    procedure FileSchemePercentC4WithLocationStaysVerbatim;
    procedure FileSchemePercentC5StaysVerbatim;
    procedure DrivePercentC5StaysVerbatim;
    procedure BarePercentC5WithLocationStaysVerbatim;
    procedure FileSchemePercentC5WithLocationStaysVerbatim;
    procedure FileSchemePercentC6StaysVerbatim;
    procedure DrivePercentC6StaysVerbatim;
    procedure BarePercentC6WithLocationStaysVerbatim;
    procedure FileSchemePercentC6WithLocationStaysVerbatim;
    procedure FileSchemePercentC7StaysVerbatim;
    procedure DrivePercentC7StaysVerbatim;
    procedure BarePercentC7WithLocationStaysVerbatim;
    procedure FileSchemePercentC7WithLocationStaysVerbatim;
    procedure FileSchemePercentC8StaysVerbatim;
    procedure DrivePercentC8StaysVerbatim;
    procedure BarePercentC8WithLocationStaysVerbatim;
    procedure FileSchemePercentC8WithLocationStaysVerbatim;
    procedure FileSchemePercentC9StaysVerbatim;
    procedure DrivePercentC9StaysVerbatim;
    procedure BarePercentC9WithLocationStaysVerbatim;
    procedure FileSchemePercentC9WithLocationStaysVerbatim;
    procedure FileSchemePercentCAStaysVerbatim;
    procedure DrivePercentCAStaysVerbatim;
    procedure BarePercentCAWithLocationStaysVerbatim;
    procedure FileSchemePercentCAWithLocationStaysVerbatim;
    procedure FileSchemePercentCBStaysVerbatim;
    procedure DrivePercentCBStaysVerbatim;
    procedure BarePercentCBWithLocationStaysVerbatim;
    procedure FileSchemePercentCBWithLocationStaysVerbatim;
    procedure FileSchemePercentCCStaysVerbatim;
    procedure DrivePercentCCStaysVerbatim;
    procedure BarePercentCCWithLocationStaysVerbatim;
    procedure FileSchemePercentCCWithLocationStaysVerbatim;
    procedure FileSchemePercentCDStaysVerbatim;
    procedure DrivePercentCDStaysVerbatim;
    procedure BarePercentCDWithLocationStaysVerbatim;
    procedure FileSchemePercentCDWithLocationStaysVerbatim;
    procedure FileSchemePercentCEStaysVerbatim;
    procedure DrivePercentCEStaysVerbatim;
    procedure BarePercentCEWithLocationStaysVerbatim;
    procedure FileSchemePercentCEWithLocationStaysVerbatim;
    procedure FileSchemePercentCFStaysVerbatim;
    procedure DrivePercentCFStaysVerbatim;
    procedure BarePercentCFWithLocationStaysVerbatim;
    procedure FileSchemePercentCFWithLocationStaysVerbatim;
    procedure FileSchemePercentD0StaysVerbatim;
    procedure DrivePercentD0StaysVerbatim;
    procedure BarePercentD0WithLocationStaysVerbatim;
    procedure FileSchemePercentD0WithLocationStaysVerbatim;
    procedure FileSchemePercentD1StaysVerbatim;
    procedure DrivePercentD1StaysVerbatim;
    procedure BarePercentD1WithLocationStaysVerbatim;
    procedure FileSchemePercentD1WithLocationStaysVerbatim;
    procedure FileSchemePercentD2StaysVerbatim;
    procedure DrivePercentD2StaysVerbatim;
    procedure BarePercentD2WithLocationStaysVerbatim;
    procedure FileSchemePercentD2WithLocationStaysVerbatim;
    procedure FileSchemePercentD3StaysVerbatim;
    procedure DrivePercentD3StaysVerbatim;
    procedure BarePercentD3WithLocationStaysVerbatim;
    procedure FileSchemePercentD3WithLocationStaysVerbatim;
    procedure FileSchemePercentD4StaysVerbatim;
    procedure DrivePercentD4StaysVerbatim;
    procedure BarePercentD4WithLocationStaysVerbatim;
    procedure FileSchemePercentD4WithLocationStaysVerbatim;
    procedure FileSchemePercentD5StaysVerbatim;
    procedure DrivePercentD5StaysVerbatim;
    procedure BarePercentD5WithLocationStaysVerbatim;
    procedure FileSchemePercentD5WithLocationStaysVerbatim;
    procedure FileSchemePercentD6StaysVerbatim;
    procedure DrivePercentD6StaysVerbatim;
    procedure BarePercentD6WithLocationStaysVerbatim;
    procedure FileSchemePercentD6WithLocationStaysVerbatim;
    procedure FileSchemePercentD7StaysVerbatim;
    procedure DrivePercentD7StaysVerbatim;
    procedure BarePercentD7WithLocationStaysVerbatim;
    procedure FileSchemePercentD7WithLocationStaysVerbatim;
    procedure FileSchemePercentD8StaysVerbatim;
    procedure DrivePercentD8StaysVerbatim;
    procedure BarePercentD8WithLocationStaysVerbatim;
    procedure FileSchemePercentD8WithLocationStaysVerbatim;
    procedure FileSchemePercentD9StaysVerbatim;
    procedure DrivePercentD9StaysVerbatim;
    procedure BarePercentD9WithLocationStaysVerbatim;
    procedure FileSchemePercentD9WithLocationStaysVerbatim;
    procedure FileSchemePercentDAStaysVerbatim;
    procedure DrivePercentDAStaysVerbatim;
    procedure BarePercentDAWithLocationStaysVerbatim;
    procedure FileSchemePercentDAWithLocationStaysVerbatim;
    procedure FileSchemePercentDBStaysVerbatim;
    procedure DrivePercentDBStaysVerbatim;
    procedure BarePercentDBWithLocationStaysVerbatim;
    procedure FileSchemePercentDBWithLocationStaysVerbatim;
    procedure FileSchemePercentDCStaysVerbatim;
    procedure DrivePercentDCStaysVerbatim;
    procedure BarePercentDCWithLocationStaysVerbatim;
    procedure FileSchemePercentDCWithLocationStaysVerbatim;
    procedure FileSchemePercentDDStaysVerbatim;
    procedure DrivePercentDDStaysVerbatim;
    procedure BarePercentDDWithLocationStaysVerbatim;
    procedure FileSchemePercentDDWithLocationStaysVerbatim;
    procedure FileSchemePercentDEStaysVerbatim;
    procedure DrivePercentDEStaysVerbatim;
    procedure BarePercentDEWithLocationStaysVerbatim;
    procedure FileSchemePercentDEWithLocationStaysVerbatim;
    procedure FileSchemePercentDFStaysVerbatim;
    procedure DrivePercentDFStaysVerbatim;
    procedure BarePercentDFWithLocationStaysVerbatim;
    procedure FileSchemePercentDFWithLocationStaysVerbatim;
    procedure FileSchemePercentE0StaysVerbatim;
    procedure DrivePercentE0StaysVerbatim;
    procedure BarePercentE0WithLocationStaysVerbatim;
    procedure FileSchemePercentE0WithLocationStaysVerbatim;
    procedure FileSchemePercentE1StaysVerbatim;
    procedure DrivePercentE1StaysVerbatim;
    procedure BarePercentE1WithLocationStaysVerbatim;
    procedure FileSchemePercentE1WithLocationStaysVerbatim;
    procedure FileSchemePercentE2StaysVerbatim;
    procedure DrivePercentE2StaysVerbatim;
    procedure BarePercentE2WithLocationStaysVerbatim;
    procedure FileSchemePercentE2WithLocationStaysVerbatim;
    procedure FileSchemePercentE3StaysVerbatim;
    procedure DrivePercentE3StaysVerbatim;
    procedure BarePercentE3WithLocationStaysVerbatim;
    procedure FileSchemePercentE3WithLocationStaysVerbatim;
    procedure FileSchemePercentE4StaysVerbatim;
    procedure DrivePercentE4StaysVerbatim;
    procedure BarePercentE4WithLocationStaysVerbatim;
    procedure FileSchemePercentE4WithLocationStaysVerbatim;
    procedure FileSchemePercentE5StaysVerbatim;
    procedure DrivePercentE5StaysVerbatim;
    procedure BarePercentE5WithLocationStaysVerbatim;
    procedure FileSchemePercentE5WithLocationStaysVerbatim;
    procedure FileSchemePercentE6StaysVerbatim;
    procedure DrivePercentE6StaysVerbatim;
    procedure BarePercentE6WithLocationStaysVerbatim;
    procedure FileSchemePercentE6WithLocationStaysVerbatim;
    procedure FileSchemePercentE7StaysVerbatim;
    procedure DrivePercentE7StaysVerbatim;
    procedure BarePercentE7WithLocationStaysVerbatim;
    procedure FileSchemePercentE7WithLocationStaysVerbatim;
    procedure FileSchemePercentE8StaysVerbatim;
    procedure DrivePercentE8StaysVerbatim;
    procedure BarePercentE8WithLocationStaysVerbatim;
    procedure FileSchemePercentE8WithLocationStaysVerbatim;
    procedure FileSchemePercentE9StaysVerbatim;
    procedure DrivePercentE9StaysVerbatim;
    procedure BarePercentE9WithLocationStaysVerbatim;
    procedure FileSchemePercentE9WithLocationStaysVerbatim;
    procedure FileSchemePercentEAStaysVerbatim;
    procedure DrivePercentEAStaysVerbatim;
    procedure BarePercentEAWithLocationStaysVerbatim;
    procedure FileSchemePercentEAWithLocationStaysVerbatim;
    procedure FileSchemePercentEBStaysVerbatim;
    procedure DrivePercentEBStaysVerbatim;
    procedure BarePercentEBWithLocationStaysVerbatim;
    procedure FileSchemePercentEBWithLocationStaysVerbatim;
    procedure FileSchemePercentECStaysVerbatim;
    procedure DrivePercentECStaysVerbatim;
    procedure BarePercentECWithLocationStaysVerbatim;
    procedure FileSchemePercentECWithLocationStaysVerbatim;
    procedure FileSchemePercentEDStaysVerbatim;
    procedure DrivePercentEDStaysVerbatim;
    procedure BarePercentEDWithLocationStaysVerbatim;
    procedure FileSchemePercentEDWithLocationStaysVerbatim;
    procedure FileSchemePercentEEStaysVerbatim;
    procedure DrivePercentEEStaysVerbatim;
    procedure BarePercentEEWithLocationStaysVerbatim;
    procedure FileSchemePercentEEWithLocationStaysVerbatim;
    procedure FileSchemePercentEFStaysVerbatim;
    procedure DrivePercentEFStaysVerbatim;
    procedure BarePercentEFWithLocationStaysVerbatim;
    procedure FileSchemePercentEFWithLocationStaysVerbatim;
    procedure FileSchemePercentF0StaysVerbatim;
    procedure DrivePercentF0StaysVerbatim;
    procedure BarePercentF0WithLocationStaysVerbatim;
    procedure FileSchemePercentF0WithLocationStaysVerbatim;
    procedure FileSchemePercentF1StaysVerbatim;
    procedure DrivePercentF1StaysVerbatim;
    procedure BarePercentF1WithLocationStaysVerbatim;
    procedure FileSchemePercentF1WithLocationStaysVerbatim;
    procedure FileSchemePercentF2StaysVerbatim;
    procedure DrivePercentF2StaysVerbatim;
    procedure BarePercentF2WithLocationStaysVerbatim;
    procedure FileSchemePercentF2WithLocationStaysVerbatim;
    procedure FileSchemePercentF3StaysVerbatim;
    procedure DrivePercentF3StaysVerbatim;
    procedure BarePercentF3WithLocationStaysVerbatim;
    procedure FileSchemePercentF3WithLocationStaysVerbatim;
    procedure FileSchemePercentF4StaysVerbatim;
    procedure DrivePercentF4StaysVerbatim;
    procedure BarePercentF4WithLocationStaysVerbatim;
    procedure FileSchemePercentF4WithLocationStaysVerbatim;
    procedure FileSchemePercentF5StaysVerbatim;
    procedure DrivePercentF5StaysVerbatim;
    procedure BarePercentF5WithLocationStaysVerbatim;
    procedure FileSchemePercentF5WithLocationStaysVerbatim;
    procedure FileSchemePercentF6StaysVerbatim;
    procedure DrivePercentF6StaysVerbatim;
    procedure BarePercentF6WithLocationStaysVerbatim;
    procedure FileSchemePercentF6WithLocationStaysVerbatim;
    procedure FileSchemePercentF7StaysVerbatim;
    procedure DrivePercentF7StaysVerbatim;
    procedure BarePercentF7WithLocationStaysVerbatim;
    procedure FileSchemePercentF7WithLocationStaysVerbatim;
    procedure FileSchemePercentF8StaysVerbatim;
    procedure DrivePercentF8StaysVerbatim;
    procedure BarePercentF8WithLocationStaysVerbatim;
    procedure FileSchemePercentF8WithLocationStaysVerbatim;
    procedure FileSchemePercentF9StaysVerbatim;
    procedure DrivePercentF9StaysVerbatim;
    procedure BarePercentF9WithLocationStaysVerbatim;
    procedure FileSchemePercentF9WithLocationStaysVerbatim;
    procedure FileSchemePercentFAStaysVerbatim;
    procedure DrivePercentFAStaysVerbatim;
    procedure BarePercentFAWithLocationStaysVerbatim;
    procedure FileSchemePercentFAWithLocationStaysVerbatim;
    procedure FileSchemePercentFBStaysVerbatim;
    procedure DrivePercentFBStaysVerbatim;
    procedure BarePercentFBWithLocationStaysVerbatim;
    procedure FileSchemePercentFBWithLocationStaysVerbatim;
    procedure FileSchemePercentFCStaysVerbatim;
    procedure DrivePercentFCStaysVerbatim;
    procedure BarePercentFCWithLocationStaysVerbatim;
    procedure FileSchemePercentFCWithLocationStaysVerbatim;
    procedure FileSchemePercentFDStaysVerbatim;
    procedure DrivePercentFDStaysVerbatim;
    procedure BarePercentFDWithLocationStaysVerbatim;
    procedure FileSchemePercentFDWithLocationStaysVerbatim;
    procedure FileSchemePercentFEStaysVerbatim;
    procedure DrivePercentFEStaysVerbatim;
    procedure BarePercentFEWithLocationStaysVerbatim;
    procedure FileSchemePercentFEWithLocationStaysVerbatim;
    procedure FileSchemePercentFFStaysVerbatim;
    procedure DrivePercentFFStaysVerbatim;
    procedure BarePercentFFWithLocationStaysVerbatim;
    procedure FileSchemePercentFFWithLocationStaysVerbatim;
    procedure FileSchemePercent40StaysVerbatim;
    procedure DrivePercent40StaysVerbatim;
    procedure BarePercent40WithLocationStaysVerbatim;
    procedure FileSchemePercent40WithLocationStaysVerbatim;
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

procedure TTerminalLinkTests.FileSchemeDriveHostStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/unit.pas', Target, Kind));
  AssertEquals('C:/work/unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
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

procedure TTerminalLinkTests.BarePlusStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:/work/my+unit.pas', Target, Kind));
  AssertEquals('C:/work/my+unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent3AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%3Aunit.pas', Target, Kind));
  AssertEquals('C:/work/my%3Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent3AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%3Aunit.pas', Target, Kind));
  AssertEquals('C:\work\my%3Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent3AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%3Awork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%3Awork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%3Awork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent3AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%3aunit.pas', Target, Kind));
  AssertEquals('C:/work/my%3aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent3AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%3Aunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%3Aunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%3Aunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent2FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2Funit.pas', Target, Kind));
  AssertEquals('C:/work/my%2Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent2FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%2Funit.pas', Target, Kind));
  AssertEquals('C:\work\my%2Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent2FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%2Fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%2Fwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%2Fwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent2FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2funit.pas', Target, Kind));
  AssertEquals('C:/work/my%2funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent2FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%2Funit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%2Funit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%2Funit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent23StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%23unit.pas', Target, Kind));
  AssertEquals('C:/work/my%23unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent23StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%23unit.pas', Target, Kind));
  AssertEquals('C:\work\my%23unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent23WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%23work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%23work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%23work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent23StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%23unit.pas', Target, Kind));
  AssertEquals('C:/work/my%23unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent23WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%23unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%23unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%23unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent3FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%3Funit.pas', Target, Kind));
  AssertEquals('C:/work/my%3Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent3FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%3Funit.pas', Target, Kind));
  AssertEquals('C:\work\my%3Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent3FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%3Fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%3Fwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%3Fwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent3FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%3funit.pas', Target, Kind));
  AssertEquals('C:/work/my%3funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent3FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%3Funit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%3Funit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%3Funit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent00StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%00unit.pas', Target, Kind));
  AssertEquals('C:/work/my%00unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent00StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%00unit.pas', Target, Kind));
  AssertEquals('C:\work\my%00unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent00WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%00work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%00work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%00work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent00StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%00unit.pas', Target, Kind));
  AssertEquals('C:/work/my%00unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent00WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%00unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%00unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%00unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent25StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%25unit.pas', Target, Kind));
  AssertEquals('C:/work/my%25unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent25StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%25unit.pas', Target, Kind));
  AssertEquals('C:\work\my%25unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent25WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%25work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%25work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%25work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent25StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%25unit.pas', Target, Kind));
  AssertEquals('C:/work/my%25unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent25WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%25unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%25unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%25unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemeBarePercentStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%unit.pas', Target, Kind));
  AssertEquals('C:/work/my%unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DriveBarePercentStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%unit.pas', Target, Kind));
  AssertEquals('C:\work\my%unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent41StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%41unit.pas', Target, Kind));
  AssertEquals('C:/work/my%41unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.LowercasePercent41StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%61unit.pas', Target, Kind));
  AssertEquals('C:/work/my%61unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent41WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%41unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%41unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%41unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemeTrailingPercentStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/myunit%.pas', Target, Kind));
  AssertEquals('C:/work/myunit%.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DriveTrailingPercentStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\myunit%.pas', Target, Kind));
  AssertEquals('C:\work\myunit%.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.TrailingPercentWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('myunit%/unit.pas:3:2', Target, Kind));
  AssertEquals('myunit%/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('myunit%/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemeIncompleteHexStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4unit.pas', Target, Kind));
  AssertEquals('C:/work/my%4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemeBadHexStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Gunit.pas', Target, Kind));
  AssertEquals('C:/work/my%4Gunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemeIncompleteHexWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%4unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%4unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent42StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%42unit.pas', Target, Kind));
  AssertEquals('C:/work/my%42unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent42StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%42unit.pas', Target, Kind));
  AssertEquals('C:\work\my%42unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent42WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%42work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%42work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%42work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent42StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%62unit.pas', Target, Kind));
  AssertEquals('C:/work/my%62unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent42WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%42unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%42unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%42unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent43StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%43unit.pas', Target, Kind));
  AssertEquals('C:/work/my%43unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent43StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%43unit.pas', Target, Kind));
  AssertEquals('C:\work\my%43unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent43WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%43work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%43work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%43work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent43StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%63unit.pas', Target, Kind));
  AssertEquals('C:/work/my%63unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent43WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%43unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%43unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%43unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent44StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%44unit.pas', Target, Kind));
  AssertEquals('C:/work/my%44unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent44StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%44unit.pas', Target, Kind));
  AssertEquals('C:\work\my%44unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent44WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%44work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%44work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%44work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent44StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%64unit.pas', Target, Kind));
  AssertEquals('C:/work/my%64unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent44WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%44unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%44unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%44unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent45StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%45unit.pas', Target, Kind));
  AssertEquals('C:/work/my%45unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent45StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%45unit.pas', Target, Kind));
  AssertEquals('C:\work\my%45unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent45WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%45work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%45work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%45work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent45StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%65unit.pas', Target, Kind));
  AssertEquals('C:/work/my%65unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent45WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%45unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%45unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%45unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent46StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%46unit.pas', Target, Kind));
  AssertEquals('C:/work/my%46unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent46StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%46unit.pas', Target, Kind));
  AssertEquals('C:\work\my%46unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent46WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%46work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%46work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%46work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent46StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%66unit.pas', Target, Kind));
  AssertEquals('C:/work/my%66unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent46WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%46unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%46unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%46unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent47StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%47unit.pas', Target, Kind));
  AssertEquals('C:/work/my%47unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent47StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%47unit.pas', Target, Kind));
  AssertEquals('C:\work\my%47unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent47WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%47work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%47work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%47work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent47StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%67unit.pas', Target, Kind));
  AssertEquals('C:/work/my%67unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent47WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%47unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%47unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%47unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent48StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%48unit.pas', Target, Kind));
  AssertEquals('C:/work/my%48unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent48StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%48unit.pas', Target, Kind));
  AssertEquals('C:\work\my%48unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent48WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%48work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%48work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%48work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent48StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%68unit.pas', Target, Kind));
  AssertEquals('C:/work/my%68unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent48WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%48unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%48unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%48unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent49StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%49unit.pas', Target, Kind));
  AssertEquals('C:/work/my%49unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent49StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%49unit.pas', Target, Kind));
  AssertEquals('C:\work\my%49unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent49WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%49work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%49work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%49work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent49StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%69unit.pas', Target, Kind));
  AssertEquals('C:/work/my%69unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent49WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%49unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%49unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%49unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent4AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Aunit.pas', Target, Kind));
  AssertEquals('C:/work/my%4Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent4AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%4Aunit.pas', Target, Kind));
  AssertEquals('C:\work\my%4Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent4AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%4Awork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%4Awork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%4Awork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent4AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Aunit.pas', Target, Kind));
  AssertEquals('C:/work/my%6Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent4AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Aunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%4Aunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%4Aunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent4BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Bunit.pas', Target, Kind));
  AssertEquals('C:/work/my%4Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent4BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%4Bunit.pas', Target, Kind));
  AssertEquals('C:\work\my%4Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent4BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%4Bwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%4Bwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%4Bwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent4BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Bunit.pas', Target, Kind));
  AssertEquals('C:/work/my%6Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent4BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Bunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%4Bunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%4Bunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent4CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Cunit.pas', Target, Kind));
  AssertEquals('C:/work/my%4Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent4CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%4Cunit.pas', Target, Kind));
  AssertEquals('C:\work\my%4Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent4CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%4Cwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%4Cwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%4Cwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent4CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Cunit.pas', Target, Kind));
  AssertEquals('C:/work/my%6Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent4CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Cunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%4Cunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%4Cunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent4DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Dunit.pas', Target, Kind));
  AssertEquals('C:/work/my%4Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent4DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%4Dunit.pas', Target, Kind));
  AssertEquals('C:\work\my%4Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent4DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%4Dwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%4Dwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%4Dwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent4DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Dunit.pas', Target, Kind));
  AssertEquals('C:/work/my%6Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent4DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Dunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%4Dunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%4Dunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent4EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Eunit.pas', Target, Kind));
  AssertEquals('C:/work/my%4Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent4EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%4Eunit.pas', Target, Kind));
  AssertEquals('C:\work\my%4Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent4EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%4Ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my%4Ework/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%4Ework/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent4EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Eunit.pas', Target, Kind));
  AssertEquals('C:/work/my%6Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent4EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Eunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%4Eunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%4Eunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent4FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Funit.pas', Target, Kind));
  AssertEquals('C:/work/my%4Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent4FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%4Funit.pas', Target, Kind));
  AssertEquals('C:\work\my%4Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent4FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%4Fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%4Fwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%4Fwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent4FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Funit.pas', Target, Kind));
  AssertEquals('C:/work/my%6Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent4FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%4Funit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%4Funit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%4Funit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent50StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%50unit.pas', Target, Kind));
  AssertEquals('C:/work/my%50unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent50StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%50unit.pas', Target, Kind));
  AssertEquals('C:\work\my%50unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent50WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%50work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%50work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%50work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent50StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%70unit.pas', Target, Kind));
  AssertEquals('C:/work/my%70unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent50WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%50unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%50unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%50unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent51StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%51unit.pas', Target, Kind));
  AssertEquals('C:/work/my%51unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent51StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%51unit.pas', Target, Kind));
  AssertEquals('C:\work\my%51unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent51WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%51work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%51work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%51work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent51StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%71unit.pas', Target, Kind));
  AssertEquals('C:/work/my%71unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent51WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%51unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%51unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%51unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent52StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%52unit.pas', Target, Kind));
  AssertEquals('C:/work/my%52unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent52StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%52unit.pas', Target, Kind));
  AssertEquals('C:\work\my%52unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent52WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%52work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%52work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%52work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent52StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%72unit.pas', Target, Kind));
  AssertEquals('C:/work/my%72unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent52WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%52unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%52unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%52unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent53StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%53unit.pas', Target, Kind));
  AssertEquals('C:/work/my%53unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent53StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%53unit.pas', Target, Kind));
  AssertEquals('C:\work\my%53unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent53WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%53work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%53work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%53work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent53StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%73unit.pas', Target, Kind));
  AssertEquals('C:/work/my%73unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent53WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%53unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%53unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%53unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent54StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%54unit.pas', Target, Kind));
  AssertEquals('C:/work/my%54unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent54StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%54unit.pas', Target, Kind));
  AssertEquals('C:\work\my%54unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent54WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%54work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%54work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%54work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent54StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%74unit.pas', Target, Kind));
  AssertEquals('C:/work/my%74unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent54WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%54unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%54unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%54unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent55StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%55unit.pas', Target, Kind));
  AssertEquals('C:/work/my%55unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent55StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%55unit.pas', Target, Kind));
  AssertEquals('C:\work\my%55unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent55WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%55work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%55work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%55work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent55StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%75unit.pas', Target, Kind));
  AssertEquals('C:/work/my%75unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent55WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%55unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%55unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%55unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent56StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%56unit.pas', Target, Kind));
  AssertEquals('C:/work/my%56unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent56StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%56unit.pas', Target, Kind));
  AssertEquals('C:\work\my%56unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent56WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%56work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%56work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%56work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent56StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%76unit.pas', Target, Kind));
  AssertEquals('C:/work/my%76unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent56WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%56unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%56unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%56unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent57StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%57unit.pas', Target, Kind));
  AssertEquals('C:/work/my%57unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent57StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%57unit.pas', Target, Kind));
  AssertEquals('C:\work\my%57unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent57WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%57work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%57work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%57work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent57StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%77unit.pas', Target, Kind));
  AssertEquals('C:/work/my%77unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent57WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%57unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%57unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%57unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent58StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%58unit.pas', Target, Kind));
  AssertEquals('C:/work/my%58unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent58StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%58unit.pas', Target, Kind));
  AssertEquals('C:\work\my%58unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent58WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%58work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%58work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%58work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent58StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%78unit.pas', Target, Kind));
  AssertEquals('C:/work/my%78unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent58WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%58unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%58unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%58unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent59StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%59unit.pas', Target, Kind));
  AssertEquals('C:/work/my%59unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent59StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%59unit.pas', Target, Kind));
  AssertEquals('C:\work\my%59unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent59WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%59work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%59work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%59work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent59StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%79unit.pas', Target, Kind));
  AssertEquals('C:/work/my%79unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent59WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%59unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%59unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%59unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent5AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Aunit.pas', Target, Kind));
  AssertEquals('C:/work/my%5Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent5AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%5Aunit.pas', Target, Kind));
  AssertEquals('C:\work\my%5Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent5AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%5Awork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%5Awork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%5Awork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent5AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Aunit.pas', Target, Kind));
  AssertEquals('C:/work/my%7Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent5AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Aunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%5Aunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%5Aunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent5BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Bunit.pas', Target, Kind));
  AssertEquals('C:/work/my%5Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent5BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%5Bunit.pas', Target, Kind));
  AssertEquals('C:\work\my%5Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent5BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%5Bwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%5Bwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%5Bwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent5BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Bunit.pas', Target, Kind));
  AssertEquals('C:/work/my%7Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent5BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Bunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%5Bunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%5Bunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent5CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Cunit.pas', Target, Kind));
  AssertEquals('C:/work/my%5Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent5CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%5Cunit.pas', Target, Kind));
  AssertEquals('C:\work\my%5Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent5CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%5Cwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%5Cwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%5Cwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent5CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Cunit.pas', Target, Kind));
  AssertEquals('C:/work/my%7Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent5CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Cunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%5Cunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%5Cunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent5DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Dunit.pas', Target, Kind));
  AssertEquals('C:/work/my%5Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent5DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%5Dunit.pas', Target, Kind));
  AssertEquals('C:\work\my%5Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent5DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%5Dwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%5Dwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%5Dwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent5DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Dunit.pas', Target, Kind));
  AssertEquals('C:/work/my%7Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent5DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Dunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%5Dunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%5Dunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent5EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Eunit.pas', Target, Kind));
  AssertEquals('C:/work/my%5Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent5EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%5Eunit.pas', Target, Kind));
  AssertEquals('C:\work\my%5Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent5EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%5Ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my%5Ework/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%5Ework/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.LowercasePercent5EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5eunit.pas', Target, Kind));
  AssertEquals('C:/work/my%5eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.FileSchemePercent5EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%5Eunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%5Eunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%5Eunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent60StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%60unit.pas', Target, Kind));
  AssertEquals('C:/work/my%60unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent60StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%60unit.pas', Target, Kind));
  AssertEquals('C:\work\my%60unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent60WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%60work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%60work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%60work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent60WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%60unit.pas:3:2', Target, Kind));
  AssertEquals('C:\work\my%60unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:\work\my%60unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent60WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%60unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%60unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%60unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent61StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%61unit.pas', Target, Kind));
  AssertEquals('C:\work\my%61unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent61WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%61work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%61work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%61work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent61WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%61unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%61unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%61unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent62StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%62unit.pas', Target, Kind));
  AssertEquals('C:\work\my%62unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent62WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%62work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%62work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%62work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent62WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%62unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%62unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%62unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent63StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%63unit.pas', Target, Kind));
  AssertEquals('C:\work\my%63unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent63WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%63work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%63work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%63work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent63WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%63unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%63unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%63unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent64StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%64unit.pas', Target, Kind));
  AssertEquals('C:\work\my%64unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent64WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%64work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%64work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%64work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent64WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%64unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%64unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%64unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent65StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%65unit.pas', Target, Kind));
  AssertEquals('C:\work\my%65unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent65WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%65work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%65work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%65work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent65WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%65unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%65unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%65unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent66StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%66unit.pas', Target, Kind));
  AssertEquals('C:\work\my%66unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent66WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%66work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%66work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%66work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent66WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%66unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%66unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%66unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent67StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%67unit.pas', Target, Kind));
  AssertEquals('C:\work\my%67unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent67WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%67work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%67work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%67work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent67WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%67unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%67unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%67unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent68StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%68unit.pas', Target, Kind));
  AssertEquals('C:\work\my%68unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent68WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%68work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%68work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%68work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent68WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%68unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%68unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%68unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent69StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%69unit.pas', Target, Kind));
  AssertEquals('C:\work\my%69unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent69WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%69work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%69work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%69work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent69WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%69unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%69unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%69unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent6AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%6Aunit.pas', Target, Kind));
  AssertEquals('C:\work\my%6Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent6AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%6Awork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%6Awork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%6Awork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent6AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Aunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%6Aunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%6Aunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent6BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%6Bunit.pas', Target, Kind));
  AssertEquals('C:\work\my%6Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent6BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%6Bwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%6Bwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%6Bwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent6BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Bunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%6Bunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%6Bunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent6CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%6Cunit.pas', Target, Kind));
  AssertEquals('C:\work\my%6Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent6CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%6Cwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%6Cwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%6Cwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent6CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Cunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%6Cunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%6Cunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent6DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%6Dunit.pas', Target, Kind));
  AssertEquals('C:\work\my%6Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent6DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%6Dwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%6Dwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%6Dwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent6DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Dunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%6Dunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%6Dunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent6EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%6Eunit.pas', Target, Kind));
  AssertEquals('C:\work\my%6Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent6EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%6Ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my%6Ework/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%6Ework/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent6EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Eunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%6Eunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%6Eunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent6FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%6Funit.pas', Target, Kind));
  AssertEquals('C:\work\my%6Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent6FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%6Fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%6Fwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%6Fwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent6FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%6Funit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%6Funit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%6Funit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent70StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%70unit.pas', Target, Kind));
  AssertEquals('C:\work\my%70unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent70WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%70work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%70work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%70work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent70WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%70unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%70unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%70unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent71StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%71unit.pas', Target, Kind));
  AssertEquals('C:\work\my%71unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent71WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%71work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%71work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%71work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent71WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%71unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%71unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%71unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent72StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%72unit.pas', Target, Kind));
  AssertEquals('C:\work\my%72unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent72WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%72work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%72work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%72work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent72WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%72unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%72unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%72unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent73StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%73unit.pas', Target, Kind));
  AssertEquals('C:\work\my%73unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent73WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%73work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%73work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%73work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent73WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%73unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%73unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%73unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent74StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%74unit.pas', Target, Kind));
  AssertEquals('C:\work\my%74unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent74WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%74work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%74work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%74work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent74WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%74unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%74unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%74unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent75StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%75unit.pas', Target, Kind));
  AssertEquals('C:\work\my%75unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent75WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%75work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%75work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%75work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent75WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%75unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%75unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%75unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent76StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%76unit.pas', Target, Kind));
  AssertEquals('C:\work\my%76unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent76WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%76work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%76work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%76work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent76WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%76unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%76unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%76unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent77StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%77unit.pas', Target, Kind));
  AssertEquals('C:\work\my%77unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent77WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%77work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%77work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%77work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent77WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%77unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%77unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%77unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent78StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%78unit.pas', Target, Kind));
  AssertEquals('C:\work\my%78unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent78WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%78work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%78work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%78work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent78WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%78unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%78unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%78unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent79StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%79unit.pas', Target, Kind));
  AssertEquals('C:\work\my%79unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent79WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%79work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%79work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%79work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent79WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%79unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%79unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%79unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent7AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%7Aunit.pas', Target, Kind));
  AssertEquals('C:\work\my%7Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent7AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%7Awork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%7Awork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%7Awork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent7AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Aunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%7Aunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%7Aunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent7BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%7Bunit.pas', Target, Kind));
  AssertEquals('C:\work\my%7Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent7BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%7Bwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%7Bwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%7Bwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent7BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Bunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%7Bunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%7Bunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent7CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%7Cunit.pas', Target, Kind));
  AssertEquals('C:\work\my%7Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent7CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%7Cwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%7Cwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%7Cwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent7CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Cunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%7Cunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%7Cunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.DrivePercent7DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%7Dunit.pas', Target, Kind));
  AssertEquals('C:\work\my%7Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent7DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%7Dwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%7Dwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%7Dwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent7DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Dunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%7Dunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%7Dunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent7FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Funit.pas', Target, Kind));
  AssertEquals('C:/work/my%7Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent7FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%7Funit.pas', Target, Kind));
  AssertEquals('C:\work\my%7Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent7FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%7Fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%7Fwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%7Fwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent7FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%7Funit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%7Funit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%7Funit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent80StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%80unit.pas', Target, Kind));
  AssertEquals('C:/work/my%80unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent80StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%80unit.pas', Target, Kind));
  AssertEquals('C:\work\my%80unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent80WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%80work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%80work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%80work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent80WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%80unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%80unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%80unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent81StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%81unit.pas', Target, Kind));
  AssertEquals('C:/work/my%81unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent81StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%81unit.pas', Target, Kind));
  AssertEquals('C:\work\my%81unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent81WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%81work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%81work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%81work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent81WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%81unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%81unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%81unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent82StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%82unit.pas', Target, Kind));
  AssertEquals('C:/work/my%82unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent82StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%82unit.pas', Target, Kind));
  AssertEquals('C:\work\my%82unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent82WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%82work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%82work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%82work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent82WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%82unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%82unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%82unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent83StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%83unit.pas', Target, Kind));
  AssertEquals('C:/work/my%83unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent83StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%83unit.pas', Target, Kind));
  AssertEquals('C:\work\my%83unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent83WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%83work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%83work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%83work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent83WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%83unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%83unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%83unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent84StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%84unit.pas', Target, Kind));
  AssertEquals('C:/work/my%84unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent84StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%84unit.pas', Target, Kind));
  AssertEquals('C:\work\my%84unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent84WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%84work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%84work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%84work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent84WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%84unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%84unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%84unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent85StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%85unit.pas', Target, Kind));
  AssertEquals('C:/work/my%85unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent85StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%85unit.pas', Target, Kind));
  AssertEquals('C:\work\my%85unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent85WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%85work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%85work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%85work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent85WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%85unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%85unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%85unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent86StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%86unit.pas', Target, Kind));
  AssertEquals('C:/work/my%86unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent86StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%86unit.pas', Target, Kind));
  AssertEquals('C:\work\my%86unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent86WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%86work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%86work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%86work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent86WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%86unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%86unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%86unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent87StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%87unit.pas', Target, Kind));
  AssertEquals('C:/work/my%87unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent87StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%87unit.pas', Target, Kind));
  AssertEquals('C:\work\my%87unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent87WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%87work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%87work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%87work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent87WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%87unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%87unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%87unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent88StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%88unit.pas', Target, Kind));
  AssertEquals('C:/work/my%88unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent88StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%88unit.pas', Target, Kind));
  AssertEquals('C:\work\my%88unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent88WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%88work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%88work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%88work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent88WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%88unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%88unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%88unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent89StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%89unit.pas', Target, Kind));
  AssertEquals('C:/work/my%89unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent89StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%89unit.pas', Target, Kind));
  AssertEquals('C:\work\my%89unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent89WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%89work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%89work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%89work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent89WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%89unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%89unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%89unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Aunit.pas', Target, Kind));
  AssertEquals('C:/work/my%8Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent8AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%8Aunit.pas', Target, Kind));
  AssertEquals('C:\work\my%8Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent8AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%8Awork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%8Awork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%8Awork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Aunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%8Aunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%8Aunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Bunit.pas', Target, Kind));
  AssertEquals('C:/work/my%8Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent8BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%8Bunit.pas', Target, Kind));
  AssertEquals('C:\work\my%8Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent8BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%8Bwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%8Bwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%8Bwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Bunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%8Bunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%8Bunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Cunit.pas', Target, Kind));
  AssertEquals('C:/work/my%8Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent8CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%8Cunit.pas', Target, Kind));
  AssertEquals('C:\work\my%8Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent8CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%8Cwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%8Cwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%8Cwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Cunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%8Cunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%8Cunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Dunit.pas', Target, Kind));
  AssertEquals('C:/work/my%8Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent8DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%8Dunit.pas', Target, Kind));
  AssertEquals('C:\work\my%8Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent8DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%8Dwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%8Dwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%8Dwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Dunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%8Dunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%8Dunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Eunit.pas', Target, Kind));
  AssertEquals('C:/work/my%8Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent8EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%8Eunit.pas', Target, Kind));
  AssertEquals('C:\work\my%8Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent8EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%8Ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my%8Ework/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%8Ework/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Eunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%8Eunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%8Eunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Funit.pas', Target, Kind));
  AssertEquals('C:/work/my%8Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent8FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%8Funit.pas', Target, Kind));
  AssertEquals('C:\work\my%8Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent8FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%8Fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%8Fwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%8Fwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent8FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%8Funit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%8Funit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%8Funit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent90StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%90unit.pas', Target, Kind));
  AssertEquals('C:/work/my%90unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent90StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%90unit.pas', Target, Kind));
  AssertEquals('C:\work\my%90unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent90WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%90work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%90work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%90work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent90WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%90unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%90unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%90unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent91StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%91unit.pas', Target, Kind));
  AssertEquals('C:/work/my%91unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent91StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%91unit.pas', Target, Kind));
  AssertEquals('C:\work\my%91unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent91WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%91work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%91work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%91work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent91WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%91unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%91unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%91unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent92StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%92unit.pas', Target, Kind));
  AssertEquals('C:/work/my%92unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent92StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%92unit.pas', Target, Kind));
  AssertEquals('C:\work\my%92unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent92WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%92work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%92work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%92work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent92WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%92unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%92unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%92unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent93StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%93unit.pas', Target, Kind));
  AssertEquals('C:/work/my%93unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent93StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%93unit.pas', Target, Kind));
  AssertEquals('C:\work\my%93unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent93WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%93work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%93work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%93work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent93WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%93unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%93unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%93unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent94StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%94unit.pas', Target, Kind));
  AssertEquals('C:/work/my%94unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent94StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%94unit.pas', Target, Kind));
  AssertEquals('C:\work\my%94unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent94WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%94work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%94work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%94work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent94WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%94unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%94unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%94unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent95StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%95unit.pas', Target, Kind));
  AssertEquals('C:/work/my%95unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent95StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%95unit.pas', Target, Kind));
  AssertEquals('C:\work\my%95unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent95WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%95work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%95work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%95work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent95WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%95unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%95unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%95unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent96StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%96unit.pas', Target, Kind));
  AssertEquals('C:/work/my%96unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent96StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%96unit.pas', Target, Kind));
  AssertEquals('C:\work\my%96unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent96WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%96work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%96work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%96work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent96WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%96unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%96unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%96unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent97StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%97unit.pas', Target, Kind));
  AssertEquals('C:/work/my%97unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent97StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%97unit.pas', Target, Kind));
  AssertEquals('C:\work\my%97unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent97WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%97work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%97work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%97work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent97WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%97unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%97unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%97unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent98StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%98unit.pas', Target, Kind));
  AssertEquals('C:/work/my%98unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent98StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%98unit.pas', Target, Kind));
  AssertEquals('C:\work\my%98unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent98WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%98work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%98work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%98work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent98WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%98unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%98unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%98unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent99StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%99unit.pas', Target, Kind));
  AssertEquals('C:/work/my%99unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent99StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%99unit.pas', Target, Kind));
  AssertEquals('C:\work\my%99unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent99WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%99work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%99work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%99work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent99WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%99unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%99unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%99unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Aunit.pas', Target, Kind));
  AssertEquals('C:/work/my%9Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent9AStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%9Aunit.pas', Target, Kind));
  AssertEquals('C:\work\my%9Aunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent9AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%9Awork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%9Awork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%9Awork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9AWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Aunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%9Aunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%9Aunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Bunit.pas', Target, Kind));
  AssertEquals('C:/work/my%9Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent9BStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%9Bunit.pas', Target, Kind));
  AssertEquals('C:\work\my%9Bunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent9BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%9Bwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%9Bwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%9Bwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9BWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Bunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%9Bunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%9Bunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Cunit.pas', Target, Kind));
  AssertEquals('C:/work/my%9Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent9CStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%9Cunit.pas', Target, Kind));
  AssertEquals('C:\work\my%9Cunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent9CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%9Cwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%9Cwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%9Cwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9CWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Cunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%9Cunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%9Cunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Dunit.pas', Target, Kind));
  AssertEquals('C:/work/my%9Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent9DStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%9Dunit.pas', Target, Kind));
  AssertEquals('C:\work\my%9Dunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent9DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%9Dwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%9Dwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%9Dwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9DWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Dunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%9Dunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%9Dunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Eunit.pas', Target, Kind));
  AssertEquals('C:/work/my%9Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent9EStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%9Eunit.pas', Target, Kind));
  AssertEquals('C:\work\my%9Eunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent9EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%9Ework/unit.pas:3:2', Target, Kind));
  AssertEquals('my%9Ework/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%9Ework/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9EWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Eunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%9Eunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%9Eunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Funit.pas', Target, Kind));
  AssertEquals('C:/work/my%9Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent9FStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%9Funit.pas', Target, Kind));
  AssertEquals('C:\work\my%9Funit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent9FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%9Fwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%9Fwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%9Fwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent9FWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%9Funit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%9Funit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%9Funit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A0unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A0unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A0work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A0work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A0work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A0unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A0unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A0unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A1unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A1unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A1work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A1work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A1work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A1unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A1unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A1unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A2unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A2unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A2work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A2work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A2work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A2unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A2unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A2unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A3unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A3unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A3work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A3work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A3work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A3unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A3unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A3unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A4unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A4unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A4work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A4work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A4work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A4unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A4unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A4unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A5unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A5unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A5work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A5work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A5work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A5unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A5unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A5unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A6unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A6unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A6work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A6work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A6work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A6unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A6unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A6unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A7unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A7unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A7work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A7work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A7work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A7unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A7unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A7unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A8unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A8unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A8work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A8work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A8work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A8unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A8unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A8unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A9unit.pas', Target, Kind));
  AssertEquals('C:/work/my%A9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentA9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%A9unit.pas', Target, Kind));
  AssertEquals('C:\work\my%A9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentA9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%A9work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%A9work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%A9work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentA9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%A9unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%A9unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%A9unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentAAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%AAunit.pas', Target, Kind));
  AssertEquals('C:/work/my%AAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentAAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%AAunit.pas', Target, Kind));
  AssertEquals('C:\work\my%AAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentAAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%AAwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%AAwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%AAwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentAAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%AAunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%AAunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%AAunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentABStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%ABunit.pas', Target, Kind));
  AssertEquals('C:/work/my%ABunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentABStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%ABunit.pas', Target, Kind));
  AssertEquals('C:\work\my%ABunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentABWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%ABwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%ABwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%ABwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentABWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%ABunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%ABunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%ABunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentACStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%ACunit.pas', Target, Kind));
  AssertEquals('C:/work/my%ACunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentACStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%ACunit.pas', Target, Kind));
  AssertEquals('C:\work\my%ACunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentACWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%ACwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%ACwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%ACwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentACWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%ACunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%ACunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%ACunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentADStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%ADunit.pas', Target, Kind));
  AssertEquals('C:/work/my%ADunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentADStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%ADunit.pas', Target, Kind));
  AssertEquals('C:\work\my%ADunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentADWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%ADwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%ADwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%ADwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentADWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%ADunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%ADunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%ADunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentAEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%AEunit.pas', Target, Kind));
  AssertEquals('C:/work/my%AEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentAEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%AEunit.pas', Target, Kind));
  AssertEquals('C:\work\my%AEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentAEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%AEwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%AEwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%AEwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentAEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%AEunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%AEunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%AEunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentAFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%AFunit.pas', Target, Kind));
  AssertEquals('C:/work/my%AFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentAFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%AFunit.pas', Target, Kind));
  AssertEquals('C:\work\my%AFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentAFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%AFwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%AFwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%AFwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentAFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%AFunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%AFunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%AFunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B0unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B0unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B0work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B0work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B0work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B0unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B0unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B0unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B1unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B1unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B1work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B1work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B1work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B1unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B1unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B1unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B2unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B2unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B2work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B2work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B2work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B2unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B2unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B2unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B3unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B3unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B3work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B3work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B3work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B3unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B3unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B3unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B4unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B4unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B4work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B4work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B4work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B4unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B4unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B4unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B5unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B5unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B5work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B5work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B5work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B5unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B5unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B5unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B6unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B6unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B6work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B6work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B6work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B6unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B6unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B6unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B7unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B7unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B7work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B7work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B7work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B7unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B7unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B7unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B8unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B8unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B8work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B8work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B8work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B8unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B8unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B8unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B9unit.pas', Target, Kind));
  AssertEquals('C:/work/my%B9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentB9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%B9unit.pas', Target, Kind));
  AssertEquals('C:\work\my%B9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentB9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%B9work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%B9work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%B9work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentB9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%B9unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%B9unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%B9unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BAunit.pas', Target, Kind));
  AssertEquals('C:/work/my%BAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentBAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%BAunit.pas', Target, Kind));
  AssertEquals('C:\work\my%BAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentBAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%BAwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%BAwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%BAwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BAunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%BAunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%BAunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BBunit.pas', Target, Kind));
  AssertEquals('C:/work/my%BBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentBBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%BBunit.pas', Target, Kind));
  AssertEquals('C:\work\my%BBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentBBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%BBwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%BBwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%BBwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BBunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%BBunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%BBunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBCStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BCunit.pas', Target, Kind));
  AssertEquals('C:/work/my%BCunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentBCStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%BCunit.pas', Target, Kind));
  AssertEquals('C:\work\my%BCunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentBCWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%BCwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%BCwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%BCwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBCWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BCunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%BCunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%BCunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BDunit.pas', Target, Kind));
  AssertEquals('C:/work/my%BDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentBDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%BDunit.pas', Target, Kind));
  AssertEquals('C:\work\my%BDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentBDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%BDwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%BDwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%BDwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BDunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%BDunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%BDunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BEunit.pas', Target, Kind));
  AssertEquals('C:/work/my%BEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentBEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%BEunit.pas', Target, Kind));
  AssertEquals('C:\work\my%BEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentBEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%BEwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%BEwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%BEwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BEunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%BEunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%BEunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BFunit.pas', Target, Kind));
  AssertEquals('C:/work/my%BFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentBFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%BFunit.pas', Target, Kind));
  AssertEquals('C:\work\my%BFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentBFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%BFwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%BFwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%BFwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentBFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%BFunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%BFunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%BFunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C0unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C0unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C0work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C0work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C0work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C0unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C0unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C0unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C1unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C1unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C1work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C1work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C1work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C1unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C1unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C1unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C2unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C2unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C2work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C2work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C2work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C2unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C2unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C2unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C3unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C3unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C3work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C3work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C3work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C3unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C3unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C3unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C4unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C4unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C4work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C4work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C4work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C4unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C4unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C4unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C5unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C5unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C5work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C5work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C5work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C5unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C5unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C5unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C6unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C6unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C6work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C6work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C6work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C6unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C6unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C6unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C7unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C7unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C7work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C7work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C7work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C7unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C7unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C7unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C8unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C8unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C8work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C8work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C8work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C8unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C8unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C8unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C9unit.pas', Target, Kind));
  AssertEquals('C:/work/my%C9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentC9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%C9unit.pas', Target, Kind));
  AssertEquals('C:\work\my%C9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentC9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%C9work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%C9work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%C9work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentC9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%C9unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%C9unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%C9unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CAunit.pas', Target, Kind));
  AssertEquals('C:/work/my%CAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentCAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%CAunit.pas', Target, Kind));
  AssertEquals('C:\work\my%CAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentCAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%CAwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%CAwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%CAwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CAunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%CAunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%CAunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CBunit.pas', Target, Kind));
  AssertEquals('C:/work/my%CBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentCBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%CBunit.pas', Target, Kind));
  AssertEquals('C:\work\my%CBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentCBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%CBwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%CBwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%CBwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CBunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%CBunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%CBunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCCStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CCunit.pas', Target, Kind));
  AssertEquals('C:/work/my%CCunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentCCStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%CCunit.pas', Target, Kind));
  AssertEquals('C:\work\my%CCunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentCCWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%CCwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%CCwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%CCwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCCWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CCunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%CCunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%CCunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CDunit.pas', Target, Kind));
  AssertEquals('C:/work/my%CDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentCDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%CDunit.pas', Target, Kind));
  AssertEquals('C:\work\my%CDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentCDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%CDwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%CDwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%CDwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CDunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%CDunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%CDunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CEunit.pas', Target, Kind));
  AssertEquals('C:/work/my%CEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentCEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%CEunit.pas', Target, Kind));
  AssertEquals('C:\work\my%CEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentCEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%CEwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%CEwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%CEwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CEunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%CEunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%CEunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CFunit.pas', Target, Kind));
  AssertEquals('C:/work/my%CFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentCFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%CFunit.pas', Target, Kind));
  AssertEquals('C:\work\my%CFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentCFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%CFwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%CFwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%CFwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentCFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%CFunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%CFunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%CFunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D0unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D0unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D0work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D0work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D0work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D0unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D0unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D0unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D1unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D1unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D1work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D1work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D1work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D1unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D1unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D1unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D2unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D2unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D2work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D2work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D2work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D2unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D2unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D2unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D3unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D3unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D3work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D3work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D3work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D3unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D3unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D3unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D4unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D4unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D4work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D4work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D4work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D4unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D4unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D4unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D5unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D5unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D5work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D5work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D5work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D5unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D5unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D5unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D6unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D6unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D6work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D6work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D6work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D6unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D6unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D6unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D7unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D7unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D7work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D7work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D7work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D7unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D7unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D7unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D8unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D8unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D8work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D8work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D8work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D8unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D8unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D8unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D9unit.pas', Target, Kind));
  AssertEquals('C:/work/my%D9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentD9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%D9unit.pas', Target, Kind));
  AssertEquals('C:\work\my%D9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentD9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%D9work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%D9work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%D9work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentD9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%D9unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%D9unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%D9unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DAunit.pas', Target, Kind));
  AssertEquals('C:/work/my%DAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentDAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%DAunit.pas', Target, Kind));
  AssertEquals('C:\work\my%DAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentDAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%DAwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%DAwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%DAwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DAunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%DAunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%DAunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DBunit.pas', Target, Kind));
  AssertEquals('C:/work/my%DBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentDBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%DBunit.pas', Target, Kind));
  AssertEquals('C:\work\my%DBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentDBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%DBwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%DBwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%DBwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DBunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%DBunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%DBunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDCStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DCunit.pas', Target, Kind));
  AssertEquals('C:/work/my%DCunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentDCStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%DCunit.pas', Target, Kind));
  AssertEquals('C:\work\my%DCunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentDCWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%DCwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%DCwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%DCwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDCWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DCunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%DCunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%DCunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DDunit.pas', Target, Kind));
  AssertEquals('C:/work/my%DDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentDDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%DDunit.pas', Target, Kind));
  AssertEquals('C:\work\my%DDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentDDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%DDwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%DDwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%DDwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DDunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%DDunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%DDunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DEunit.pas', Target, Kind));
  AssertEquals('C:/work/my%DEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentDEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%DEunit.pas', Target, Kind));
  AssertEquals('C:\work\my%DEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentDEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%DEwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%DEwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%DEwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DEunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%DEunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%DEunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DFunit.pas', Target, Kind));
  AssertEquals('C:/work/my%DFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentDFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%DFunit.pas', Target, Kind));
  AssertEquals('C:\work\my%DFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentDFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%DFwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%DFwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%DFwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentDFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%DFunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%DFunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%DFunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E0unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E0unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E0work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E0work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E0work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E0unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E0unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E0unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E1unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E1unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E1work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E1work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E1work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E1unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E1unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E1unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E2unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E2unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E2work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E2work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E2work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E2unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E2unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E2unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E3unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E3unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E3work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E3work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E3work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E3unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E3unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E3unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E4unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E4unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E4work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E4work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E4work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E4unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E4unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E4unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E5unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E5unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E5work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E5work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E5work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E5unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E5unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E5unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E6unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E6unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E6work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E6work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E6work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E6unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E6unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E6unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E7unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E7unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E7work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E7work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E7work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E7unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E7unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E7unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E8unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E8unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E8work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E8work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E8work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E8unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E8unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E8unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E9unit.pas', Target, Kind));
  AssertEquals('C:/work/my%E9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentE9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%E9unit.pas', Target, Kind));
  AssertEquals('C:\work\my%E9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentE9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%E9work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%E9work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%E9work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentE9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%E9unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%E9unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%E9unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EAunit.pas', Target, Kind));
  AssertEquals('C:/work/my%EAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentEAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%EAunit.pas', Target, Kind));
  AssertEquals('C:\work\my%EAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentEAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%EAwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%EAwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%EAwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EAunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%EAunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%EAunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EBunit.pas', Target, Kind));
  AssertEquals('C:/work/my%EBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentEBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%EBunit.pas', Target, Kind));
  AssertEquals('C:\work\my%EBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentEBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%EBwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%EBwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%EBwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EBunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%EBunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%EBunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentECStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%ECunit.pas', Target, Kind));
  AssertEquals('C:/work/my%ECunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentECStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%ECunit.pas', Target, Kind));
  AssertEquals('C:\work\my%ECunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentECWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%ECwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%ECwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%ECwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentECWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%ECunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%ECunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%ECunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EDunit.pas', Target, Kind));
  AssertEquals('C:/work/my%EDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentEDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%EDunit.pas', Target, Kind));
  AssertEquals('C:\work\my%EDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentEDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%EDwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%EDwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%EDwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EDunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%EDunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%EDunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EEunit.pas', Target, Kind));
  AssertEquals('C:/work/my%EEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentEEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%EEunit.pas', Target, Kind));
  AssertEquals('C:\work\my%EEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentEEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%EEwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%EEwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%EEwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EEunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%EEunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%EEunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EFunit.pas', Target, Kind));
  AssertEquals('C:/work/my%EFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentEFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%EFunit.pas', Target, Kind));
  AssertEquals('C:\work\my%EFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentEFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%EFwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%EFwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%EFwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentEFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%EFunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%EFunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%EFunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F0unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF0StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F0unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F0unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F0work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F0work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F0work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF0WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F0unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F0unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F0unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F1unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF1StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F1unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F1unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F1work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F1work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F1work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF1WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F1unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F1unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F1unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F2unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF2StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F2unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F2unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F2work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F2work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F2work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF2WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F2unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F2unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F2unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F3unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF3StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F3unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F3unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F3work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F3work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F3work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF3WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F3unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F3unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F3unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F4unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF4StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F4unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F4unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F4work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F4work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F4work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF4WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F4unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F4unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F4unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F5unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF5StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F5unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F5unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F5work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F5work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F5work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF5WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F5unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F5unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F5unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F6unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF6StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F6unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F6unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F6work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F6work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F6work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF6WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F6unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F6unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F6unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F7unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF7StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F7unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F7unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F7work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F7work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F7work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF7WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F7unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F7unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F7unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F8unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF8StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F8unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F8unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F8work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F8work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F8work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF8WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F8unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F8unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F8unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F9unit.pas', Target, Kind));
  AssertEquals('C:/work/my%F9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentF9StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%F9unit.pas', Target, Kind));
  AssertEquals('C:\work\my%F9unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentF9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%F9work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%F9work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%F9work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentF9WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%F9unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%F9unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%F9unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FAunit.pas', Target, Kind));
  AssertEquals('C:/work/my%FAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentFAStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%FAunit.pas', Target, Kind));
  AssertEquals('C:\work\my%FAunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentFAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%FAwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%FAwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%FAwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFAWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FAunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%FAunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%FAunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FBunit.pas', Target, Kind));
  AssertEquals('C:/work/my%FBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentFBStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%FBunit.pas', Target, Kind));
  AssertEquals('C:\work\my%FBunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentFBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%FBwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%FBwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%FBwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFBWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FBunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%FBunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%FBunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFCStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FCunit.pas', Target, Kind));
  AssertEquals('C:/work/my%FCunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentFCStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%FCunit.pas', Target, Kind));
  AssertEquals('C:\work\my%FCunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentFCWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%FCwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%FCwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%FCwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFCWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FCunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%FCunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%FCunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FDunit.pas', Target, Kind));
  AssertEquals('C:/work/my%FDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentFDStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%FDunit.pas', Target, Kind));
  AssertEquals('C:\work\my%FDunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentFDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%FDwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%FDwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%FDwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFDWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FDunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%FDunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%FDunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FEunit.pas', Target, Kind));
  AssertEquals('C:/work/my%FEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentFEStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%FEunit.pas', Target, Kind));
  AssertEquals('C:\work\my%FEunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentFEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%FEwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%FEwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%FEwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFEWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FEunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%FEunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%FEunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FFunit.pas', Target, Kind));
  AssertEquals('C:/work/my%FFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercentFFStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%FFunit.pas', Target, Kind));
  AssertEquals('C:\work\my%FFunit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercentFFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%FFwork/unit.pas:3:2', Target, Kind));
  AssertEquals('my%FFwork/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%FFwork/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercentFFWithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%FFunit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%FFunit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%FFunit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent40StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%40unit.pas', Target, Kind));
  AssertEquals('C:/work/my%40unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.DrivePercent40StaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
begin
  AssertTrue(TryResolveTerminalLinkOpen('C:\work\my%40unit.pas', Target, Kind));
  AssertEquals('C:\work\my%40unit.pas', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
end;

procedure TTerminalLinkTests.BarePercent40WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('my%40work/unit.pas:3:2', Target, Kind));
  AssertEquals('my%40work/unit.pas:3:2', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('my%40work/unit.pas', SplitPath);
  AssertEquals(3, SplitLine);
  AssertEquals(2, SplitColumn);
end;

procedure TTerminalLinkTests.FileSchemePercent40WithLocationStaysVerbatim;
var
  Target: string;
  Kind: TTyTerminalLinkKind;
  SplitPath: string;
  SplitLine: Integer;
  SplitColumn: Integer;
begin
  AssertTrue(TryResolveTerminalLinkOpen('file://C:/work/my%40unit.pas:1:1', Target, Kind));
  AssertEquals('C:/work/my%40unit.pas:1:1', Target);
  AssertEquals(Ord(tlkFile), Ord(Kind));
  AssertTrue(TrySplitTerminalFileLocation(Target, SplitPath, SplitLine, SplitColumn));
  AssertEquals('C:/work/my%40unit.pas', SplitPath);
  AssertEquals(1, SplitLine);
  AssertEquals(1, SplitColumn);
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

initialization
  RegisterTest(TTerminalLinkTests);

end.
