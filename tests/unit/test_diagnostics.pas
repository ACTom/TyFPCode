unit test_diagnostics;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.build.diagnostics, tyfpcode.core.documentstore,
  tyfpcode.core.workspaceedit,
  tyfpcode.ui.problems, tyfpcode.ui.quickfix;

type
  TDiagnosticTests = class(TTestCase)
  private
    procedure AssertDiagnostic(const ALine, AFileName: string;
      ALineNumber, AColumn: Integer; ASeverity: TCompilerDiagnosticSeverity;
      const AMessage: string);
  published
    procedure ParsesFatalDiagnosticLiterally;
    procedure ParsesWarningDiagnosticLiterally;
    procedure ParsesNoteDiagnosticLiterally;
    procedure RejectsCompilerBannerLiterally;
    procedure MapsHintAndErrorSeverities;
    procedure ParsesWindowsPathWithSpacesAndParentheses;
    procedure RejectsMalformedAndNonPositiveLocations;
    procedure ProjectionRebuildsTwoDiagnosticsFromTwoOutputRows;
    procedure ProjectionFiltersErrorsOnly;
    procedure ProjectionMapsProblemsRowBackToOutputRow;
    procedure ProjectionClearsOnNewBuildStart;
    procedure ProjectionFilteredRowTextSkipsNonMatching;
    procedure ProjectionGroupsTwoFilesWithHeaderText;
    procedure ProjectionFilteredGroupsDropTheEmptiedFile;
    procedure ProjectionMemoLinesMapHeadersToNoOp;
    procedure ProjectionScopeNarrowsTwoFilesToOneGroup;
    procedure ProjectionScopePlusSeverityCompose;
    procedure ProjectionTotalsHonorScope;
    procedure ProjectionScopeMatchingIsExactNotPrefix;
    procedure ProjectionContextNarrowsTwoContextsToOneGroup;
    procedure ProjectionContextPlusProjectScopeCompose;
    procedure ProjectionContextTotalsHonorContext;
    procedure ProjectionContextMatchingIsExactNotPrefix;
    procedure ProjectionFullContextNarrowsOnTargetSwitch;
    procedure ProjectionFullContextNarrowsOnFingerprintSwitch;
    procedure ProjectionFullContextPlusProjectScopePlusProfileCompose;
    procedure ProjectionFullContextTotalsHonorFullContext;
    procedure ProjectionProducerNarrowsTwoProducersToOneGroup;
    procedure ProjectionProducerPlusProjectScopePlusContextCompose;
    procedure ProjectionProducerTotalsHonorProducer;
    procedure ProjectionProducerMatchingIsCaseInsensitiveNotPrefix;
    procedure ProjectionLifecycleNarrowsTwoLifetimesToOneGroup;
    procedure ProjectionLifecyclePlusScopesCompose;
    procedure ProjectionLifecycleTotalsHonorLifecycle;
    procedure ProjectionLifecycleMatchingIsCaseInsensitiveNotPrefix;
    procedure ProjectionCollapseHidesEntriesKeepsHeadersAndCounts;
    procedure ProjectionCollapseToggleRestoresExpandedMapping;
    procedure ProjectionCollapseClearResetsCollapsedGroups;
    procedure ProjectionCollapseComposesWithProjectScopeAndMarksHeader;
    procedure ProjectionBatchIdentityAssignsStageOrderSequence;
    procedure ProjectionBatchIdentitySurvivesFilterAndProjectScope;
    procedure ProjectionBatchIdentityHeadersAndPastEndReadZero;
    procedure ProjectionBatchIdentityClearRestartsSequence;
    procedure ProjectionStableIdentityAssignsDistinctValues;
    procedure ProjectionStableIdentityRestageReproducesValue;
    procedure ProjectionStableIdentityDuplicateSharesValueWithTwoBatches;
    procedure ProjectionStableIdentitySurvivesFilterScopeAndCollapse;
    procedure ProjectionStableIdentityHeadersAndPastEndReadEmpty;
    procedure ProjectionCodeParsesLeadingNumberInStageOrder;
    procedure ProjectionCodeRowTextKeepsCodeInlineByteIdentical;
    procedure ProjectionCodeAloneChangesStableValue;
    procedure ProjectionCodeSurvivesFilterScopeAndCollapse;
    procedure ProjectionCodeHeadersAndPastEndReadEmpty;
    procedure ProjectionOperationAssignsStageOrderWithLegacyEmpty;
    procedure ProjectionOperationSurvivesFilterScopeAndCollapse;
    procedure ProjectionOperationSharesStableAcrossOwners;
    procedure ProjectionOperationHeadersAndPastEndReadEmpty;
    procedure ProjectionRangeEndDefaultsToStartInStageOrder;
    procedure ProjectionRangeRowTextKeepsNoRangeSuffix;
    procedure ProjectionRangeSharesStableAcrossRestage;
    procedure ProjectionRangeEndExcludedFromStableHash;
    procedure ProjectionRangeSurvivesFilterScopeAndCollapse;
    procedure ProjectionRangeHeadersAndPastEndReadZero;
    procedure ProjectionRelatedDefaultsEmptyInStageOrder;
    procedure ProjectionRelatedRowTextKeepsNoRelatedSuffix;
    procedure ProjectionRelatedSharesStableAcrossRestage;
    procedure ProjectionRelatedExcludedFromStableHash;
    procedure ProjectionRelatedSurvivesFilterScopeAndCollapse;
    procedure ProjectionRelatedHeadersAndPastEndReadEmpty;
    procedure ProjectionTagsDefaultsEmptyInStageOrder;
    procedure ProjectionTagsRowTextKeepsNoTagSuffix;
    procedure ProjectionTagsSharesStableAcrossRestage;
    procedure ProjectionTagsExcludedFromStableHash;
    procedure ProjectionTagsSurvivesFilterScopeAndCollapse;
    procedure ProjectionTagsHeadersAndPastEndReadEmpty;
    procedure ProjectionFixesDefaultsEmptyInStageOrder;
    procedure ProjectionFixesRowTextKeepsNoFixSuffix;
    procedure ProjectionFixesSharesStableAcrossRestage;
    procedure ProjectionFixesExcludedFromStableHash;
    procedure ProjectionFixesSurvivesFilterScopeAndCollapse;
    procedure ProjectionFixesHeadersAndPastEndReadEmpty;
    procedure ProjectionLiveSessionAssignsStageOrderWithLegacyEmpty;
    procedure ProjectionLiveSessionRowTextKeepsNoSessionSuffix;
    procedure ProjectionLiveSessionSharesStableAcrossRestage;
    procedure ProjectionLiveSessionExcludedFromStableHash;
    procedure ProjectionLiveSessionSurvivesFilterScopeAndCollapse;
    procedure ProjectionLiveSessionHeadersAndPastEndReadEmpty;
    procedure QuickFixPreviewReturnsBoundEditWithZeroWrites;
    procedure QuickFixApplyCommitsOnceThroughStore;
    procedure QuickFixUnknownFixRefusesWithZeroWrites;
    procedure QuickFixStaleVersionRefusesWithZeroWrites;
    procedure QuickFixOverlappingSpanRefusesWithZeroWrites;
    procedure QuickFixTwoStablesStayIndependent;
    procedure RetirementRemovesOnlyNamedOperationKeepingOthers;
    procedure RetirementEmptyAndUnknownRemoveNothing;
    procedure RetirementPreservesBatchIdentitiesWithoutReuse;
    procedure RetirementKeepsStableIdentitiesOfSurvivors;
    procedure RetirementPrunesOnlyEmptiedCollapsedFiles;
    procedure RetirementKeepsHeadersWellFormedAfterRetire;
    procedure RestageRebuildReplacesOnlyNamedBatchKeepingOthers;
    procedure RestageEmptyRestagesNothing;
    procedure RestageUnknownStagesFreshRowsWhileRetiringNothing;
    procedure RestagePreservesBatchIdentitiesWithoutReuse;
    procedure RestageKeepsStableIdentitiesOfSurvivors;
    procedure RestagePrunesOnlyEmptiedCollapsedFiles;
    procedure RestageKeepsHeadersWellFormedAfterRestage;
    procedure OwnerGenerationRemovesOnlyNamedPairKeepingOthers;
    procedure OwnerGenerationEmptyAndUnknownRemoveNothing;
    procedure OwnerGenerationPreservesBatchIdentitiesWithoutReuse;
    procedure OwnerGenerationKeepsStableIdentitiesOfSurvivors;
    procedure OwnerGenerationPrunesOnlyEmptiedCollapsedFiles;
    procedure OwnerGenerationKeepsHeadersWellFormedAfterRetire;
    procedure TargetMappingGroupsUnderLocalWhileRawKeepsTarget;
    procedure TargetMappingEmptyAndUnmappedStageUnchanged;
    procedure TargetMappingClearRestoresIdentityWithoutRewritingHistory;
    procedure TargetMappingMapsRelatedLocationsWithEntry;
    procedure TargetMappingPreservesBatchAndStableFollowsLocal;
    procedure TargetMappingKeepsHeadersWellFormedAfterMapping;
    procedure ColonGccParsesSeverityWithProducer;
    procedure ColonGccSeverityIsCaseInsensitive;
    procedure ColonMakeBareDefaultsErrorWithColumnOne;
    procedure ColonMakeWithColumnParsesFileLineColumn;
    procedure ColonDrivePrefixStaysIntact;
    procedure ColonRejectsUnknownSeverityAndBadLocations;
    procedure ColonProjectionGroupsLikeFpc;
    procedure HeapTrcFrameParsesFileLineWithWarning;
    procedure HeapTrcAbsoluteFrameKeepsDrivePath;
    procedure HeapTrcRejectsAddressOnlyHeadersAndBadLocations;
    procedure HeapTrcProjectionGroupsLikeFpc;
    procedure GenericMatcherParsesFourGroupsWithError;
    procedure GenericMatcherShortFormDefaultsColumnOne;
    procedure GenericMatcherMalformedDegradesWithReason;
    procedure GenericMatcherRejectsBadLocations;
    procedure GenericMatcherProjectionGroupsLikeFpc;
    procedure MultilineFourGroupsJoinContinuationsWithError;
    procedure MultilineShortFormDefaultsColumnOne;
    procedure MultilineBoundCompletesAtMaxLinesWithFreshStart;
    procedure MultilineStaleCompletesByAgeWhileHugeAgePends;
    procedure MultilineMalformedDegradesWithReason;
    procedure MultilineRejectsBadStartLocations;
  end;

implementation

procedure TDiagnosticTests.AssertDiagnostic(const ALine, AFileName: string;
  ALineNumber, AColumn: Integer; ASeverity: TCompilerDiagnosticSeverity;
  const AMessage: string);
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue('parse diagnostic: ' + ALine,
    TCompilerDiagnosticParser.TryParse(ALine, Diagnostic));
  AssertEquals(AFileName, Diagnostic.FileName);
  AssertEquals(ALineNumber, Diagnostic.Line);
  AssertEquals(AColumn, Diagnostic.Column);
  AssertEquals(Ord(ASeverity), Ord(Diagnostic.Severity));
  AssertEquals(AMessage, Diagnostic.MessageText);
  AssertEquals(ALine, Diagnostic.RawLine);
end;

procedure TDiagnosticTests.ParsesFatalDiagnosticLiterally;
const
  LineText = 'hello.lpr(3,2) Fatal: Syntax error, BEGIN expected but identifier WRITELN found';
begin
  AssertDiagnostic(LineText, 'hello.lpr', 3, 2, cdsFatal,
    'Syntax error, BEGIN expected but identifier WRITELN found');
end;

procedure TDiagnosticTests.ParsesWarningDiagnosticLiterally;
const
  LineText = 'unit1.pas(8,4) Warning: Symbol "OldApi" is deprecated';
begin
  AssertDiagnostic(LineText, 'unit1.pas', 8, 4, cdsWarning,
    'Symbol "OldApi" is deprecated');
end;

procedure TDiagnosticTests.ParsesNoteDiagnosticLiterally;
const
  LineText = 'main.pas(10,1) Note: Local variable "X" is assigned but never used';
begin
  AssertDiagnostic(LineText, 'main.pas', 10, 1, cdsNote,
    'Local variable "X" is assigned but never used');
end;

procedure TDiagnosticTests.RejectsCompilerBannerLiterally;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'Free Pascal Compiler version 3.2.2', Diagnostic));
end;

procedure TDiagnosticTests.MapsHintAndErrorSeverities;
begin
  AssertDiagnostic('u.pas(1,2) Hint: Inline candidate', 'u.pas', 1, 2,
    cdsHint, 'Inline candidate');
  AssertDiagnostic('u.pas(2,3) Error: Identifier not found', 'u.pas', 2, 3,
    cdsError, 'Identifier not found');
end;

procedure TDiagnosticTests.ParsesWindowsPathWithSpacesAndParentheses;
const
  LineText = 'C:\Work Files\pkg(test)\my unit(legacy).pas(27,6) Warning: keep (this) text';
begin
  AssertDiagnostic(LineText,
    'C:\Work Files\pkg(test)\my unit(legacy).pas', 27, 6, cdsWarning,
    'keep (this) text');
end;

procedure TDiagnosticTests.RejectsMalformedAndNonPositiveLocations;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'unit.pas(0,1) Error: zero line', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'unit.pas(1,0) Error: zero column', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'unit.pas(x,1) Error: bad line', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'unit.pas(1,1) Unknown: bad severity', Diagnostic));
end;

procedure TDiagnosticTests.ProjectionRebuildsTwoDiagnosticsFromTwoOutputRows;
var
  Projection: TTyProblemsProjection;
  First: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    AssertEquals(2, Projection.Count);
    AssertEquals('alpha.pas', Projection.DiagnosticAt(0).FileName);
    AssertEquals('beta.pas', Projection.DiagnosticAt(1).FileName);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFiltersErrorsOnly;
var
  Projection: TTyProblemsProjection;
  First: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    AssertEquals(1, Projection.FilteredCount([cdsError]));
    AssertEquals(2, Projection.FilteredCount([cdsError, cdsWarning]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionMapsProblemsRowBackToOutputRow;
var
  Projection: TTyProblemsProjection;
  First: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Error: Second failure', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    AssertEquals(9, Projection.OutputRowAt(1));
    AssertTrue(Projection.TryFilteredAt(1, [cdsError], Mapped, MappedRow));
    AssertEquals('beta.pas', Mapped.FileName);
    AssertEquals(9, MappedRow);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionClearsOnNewBuildStart;
var
  Projection: TTyProblemsProjection;
  First: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4);
    AssertEquals(1, Projection.Count);
    Projection.Clear;
    AssertEquals(0, Projection.Count);
    AssertEquals(0, Projection.FilteredCount([cdsError]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFilteredRowTextSkipsNonMatching;
var
  Projection: TTyProblemsProjection;
  First: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'gamma.pas(1,1) Hint: Third hint', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertEquals(1, Projection.FilteredCount([cdsWarning]));
    AssertEquals('[Warning] beta.pas(8,4): Second warning',
      Projection.FilteredRowText(0, [cdsWarning]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionGroupsTwoFilesWithHeaderText;
var
  Projection: TTyProblemsProjection;
  First: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  All: TCompilerDiagnosticSeverities;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertEquals(2, Projection.GroupCount(All));
    AssertEquals('alpha.pas', Projection.GroupFileName(0, All));
    AssertEquals(2, Projection.GroupEntryCount(0, All));
    AssertEquals('beta.pas', Projection.GroupFileName(1, All));
    AssertEquals(1, Projection.GroupEntryCount(1, All));
    AssertEquals('alpha.pas (2)', Projection.GroupHeaderText(0, All));
    AssertEquals('beta.pas (1)', Projection.GroupHeaderText(1, All));
    AssertTrue(Projection.GroupedEntry(0, 1, All, Mapped, MappedRow));
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(12, MappedRow);
    AssertEquals('[Warning] alpha.pas(5,1): Third warning',
      Projection.GroupedRowText(0, 1, All));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFilteredGroupsDropTheEmptiedFile;
var
  Projection: TTyProblemsProjection;
  First: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertEquals(1, Projection.GroupCount([cdsError]));
    AssertEquals('alpha.pas', Projection.GroupFileName(0, [cdsError]));
    AssertEquals('alpha.pas (1)', Projection.GroupHeaderText(0, [cdsError]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionMemoLinesMapHeadersToNoOp;
var
  Projection: TTyProblemsProjection;
  First: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  All: TCompilerDiagnosticSeverities;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertTrue(Projection.TryMemoLine(0, All, IsHeader, Mapped, MappedRow));
    AssertTrue('the first memo line is a header', IsHeader);
    AssertTrue(Projection.TryMemoLine(1, All, IsHeader, Mapped, MappedRow));
    AssertFalse('the second memo line is an entry', IsHeader);
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(4, MappedRow);
    AssertTrue(Projection.TryMemoLine(2, All, IsHeader, Mapped, MappedRow));
    AssertFalse('the third memo line is an entry', IsHeader);
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(12, MappedRow);
    AssertTrue(Projection.TryMemoLine(3, All, IsHeader, Mapped, MappedRow));
    AssertTrue('the fourth memo line is a header', IsHeader);
    AssertTrue(Projection.TryMemoLine(4, All, IsHeader, Mapped, MappedRow));
    AssertFalse('the fifth memo line is an entry', IsHeader);
    AssertEquals('beta.pas', Mapped.FileName);
    AssertEquals(9, MappedRow);
    AssertFalse('past the last line maps to nothing',
      Projection.TryMemoLine(5, All, IsHeader, Mapped, MappedRow));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionScopeNarrowsTwoFilesToOneGroup;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Units.Add('alpha.pas');
    AssertEquals(1, Projection.GroupCountInProject(All, Units));
    AssertEquals('alpha.pas',
      Projection.GroupFileNameInProject(0, All, Units));
    AssertEquals(2, Projection.GroupEntryCountInProject(0, All, Units));
    AssertEquals('alpha.pas (2)',
      Projection.GroupHeaderTextInProject(0, All, Units));
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionScopePlusSeverityCompose;
var
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
begin
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Hint: Third hint', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Units.Add('alpha.pas');
    AssertEquals(1,
      Projection.GroupCountInProject([cdsError, cdsFatal], Units));
    AssertEquals('alpha.pas (1)',
      Projection.GroupHeaderTextInProject(0, [cdsError, cdsFatal], Units));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.GroupedRowTextInProject(0, 0, [cdsError, cdsFatal], Units));
    AssertTrue(Projection.TryMemoLineInProject(1, [cdsError, cdsFatal],
      Units, IsHeader, Mapped, MappedRow));
    AssertFalse('the scoped entry line is an entry', IsHeader);
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(4, MappedRow);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionTotalsHonorScope;
var
  All: TCompilerDiagnosticSeverities;
  Errors: Integer;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  Warnings: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Units.Add('alpha.pas');
    Projection.ProblemTotals(All, Units, Errors, Warnings);
    AssertEquals(1, Errors);
    AssertEquals(1, Warnings);
    Projection.ProblemTotals(All, nil, Errors, Warnings);
    AssertEquals(1, Errors);
    AssertEquals(2, Warnings);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionScopeMatchingIsExactNotPrefix;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Units: TStringList;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'xalpha.pas(8,4) Error: Second failure', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Units.Add('alpha.pas');
    Units.Add('');
    AssertEquals(1, Projection.GroupCountInProject(All, Units));
    AssertEquals('alpha.pas',
      Projection.GroupFileNameInProject(0, All, Units));
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionContextNarrowsTwoContextsToOneGroup;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Fourth: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'gamma.pas(1,1) Error: Fourth failure', Fourth));
    Projection.Add(First, 4, 'demo.lpi', 'Debug');
    Projection.Add(Second, 9, 'demo.lpi', 'Release');
    Projection.Add(Third, 12, 'demo.lpi', 'Debug');
    Projection.Add(Fourth, 15);
    AssertEquals(1, Projection.GroupCountInBuildContext(All, nil,
      'demo.lpi', 'Debug'));
    AssertEquals('alpha.pas', Projection.GroupFileNameInBuildContext(0, All,
      nil, 'demo.lpi', 'Debug'));
    AssertEquals(2, Projection.GroupEntryCountInBuildContext(0, All, nil,
      'demo.lpi', 'Debug'));
    AssertEquals('alpha.pas (2)',
      Projection.GroupHeaderTextInBuildContext(0, All, nil, 'demo.lpi',
      'Debug'));
    AssertEquals(1, Projection.GroupCountInBuildContext(All, nil,
      'demo.lpi', 'Release'));
    AssertEquals(1, Projection.GroupCountInBuildContext(All, nil, '', ''));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionContextPlusProjectScopeCompose;
var
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
begin
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'demo.lpi', 'Debug');
    Projection.Add(Second, 9, 'demo.lpi', 'Release');
    Projection.Add(Third, 12, 'demo.lpi', 'Release');
    Units.Add('alpha.pas');
    AssertEquals(1, Projection.GroupCountInBuildContext(
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Release'));
    AssertEquals('alpha.pas (1)',
      Projection.GroupHeaderTextInBuildContext(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Release'));
    AssertEquals('[Warning] alpha.pas(5,1): Third warning',
      Projection.GroupedRowTextInBuildContext(0, 0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Release'));
    AssertTrue(Projection.TryMemoLineInBuildContext(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Release', IsHeader, Mapped, MappedRow));
    AssertFalse('the context entry line is an entry', IsHeader);
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(12, MappedRow);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionContextTotalsHonorContext;
var
  All: TCompilerDiagnosticSeverities;
  Errors: Integer;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Warnings: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'demo.lpi', 'Debug');
    Projection.Add(Second, 9, 'demo.lpi', 'Release');
    Projection.Add(Third, 12, 'demo.lpi', 'Debug');
    Projection.ProblemTotalsInBuildContext(All, nil, 'demo.lpi', 'Debug',
      Errors, Warnings);
    AssertEquals(1, Errors);
    AssertEquals(1, Warnings);
    Projection.ProblemTotalsInBuildContext(All, nil, 'demo.lpi', 'Release',
      Errors, Warnings);
    AssertEquals(0, Errors);
    AssertEquals(1, Warnings);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionContextMatchingIsExactNotPrefix;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Fourth: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(8,4) Error: Second failure', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(5,1) Error: Third failure', Third));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(7,1) Error: Fourth failure', Fourth));
    Projection.Add(First, 4, 'demo.lpi', 'Debug');
    Projection.Add(Second, 9, 'demo.lpi', 'XDebug');
    Projection.Add(Third, 12, 'demo.lpi', 'DEBUG');
    Projection.Add(Fourth, 15, 'xdemo.lpi', 'Debug');
    AssertEquals(2, Projection.GroupCountInBuildContext(All, nil,
      'demo.lpi', 'Debug'));
    AssertEquals('alpha.pas', Projection.GroupFileNameInBuildContext(0, All,
      nil, 'demo.lpi', 'Debug'));
    AssertEquals(1, Projection.GroupEntryCountInBuildContext(0, All, nil,
      'demo.lpi', 'Debug'));
    AssertEquals('beta.pas', Projection.GroupFileNameInBuildContext(1, All,
      nil, 'demo.lpi', 'Debug'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFullContextNarrowsOnTargetSwitch;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'demo.lpi', 'Debug', 'aarch64', 'win64',
      'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P1');
    AssertEquals(1, Projection.GroupCountInFullContext(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1'));
    AssertEquals('alpha.pas', Projection.GroupFileNameInFullContext(0, All,
      nil, 'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1',
      'P1'));
    AssertEquals(2, Projection.GroupEntryCountInFullContext(0, All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1'));
    AssertEquals('alpha.pas (2)',
      Projection.GroupHeaderTextInFullContext(0, All, nil, 'demo.lpi',
      'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1'));
    AssertEquals(1, Projection.GroupCountInFullContext(All, nil,
      'demo.lpi', 'Debug', 'aarch64', 'win64', 'win32', '', 'F1', 'P1'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFullContextNarrowsOnFingerprintSwitch;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Error: Second failure', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'gamma.pas(5,1) Error: Third failure', Third));
    Projection.Add(First, 4, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F2', 'P1');
    Projection.Add(Third, 12, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P1');
    AssertEquals(2, Projection.GroupCountInFullContext(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1'));
    AssertEquals(1, Projection.GroupCountInFullContext(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F2', 'P1'));
    AssertEquals('beta.pas', Projection.GroupFileNameInFullContext(0, All,
      nil, 'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F2',
      'P1'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFullContextPlusProjectScopePlusProfileCompose;
var
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
begin
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P2');
    Projection.Add(Third, 12, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P1');
    Units.Add('alpha.pas');
    AssertEquals(1, Projection.GroupCountInFullContext(
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1'));
    AssertEquals('alpha.pas (1)',
      Projection.GroupHeaderTextInFullContext(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1'));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.GroupedRowTextInFullContext(0, 0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1'));
    AssertTrue(Projection.TryMemoLineInFullContext(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      IsHeader, Mapped, MappedRow));
    AssertFalse('the full context entry line is an entry', IsHeader);
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(4, MappedRow);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFullContextTotalsHonorFullContext;
var
  All: TCompilerDiagnosticSeverities;
  Errors: Integer;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Warnings: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P2');
    Projection.Add(Third, 12, 'demo.lpi', 'Debug', 'x86_64', 'win64',
      'win32', '', 'F1', 'P1');
    Projection.ProblemTotalsInFullContext(All, nil, 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1', Errors, Warnings);
    AssertEquals(1, Errors);
    AssertEquals(1, Warnings);
    Projection.ProblemTotalsInFullContext(All, nil, 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P2', Errors, Warnings);
    AssertEquals(0, Errors);
    AssertEquals(1, Warnings);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionProducerNarrowsTwoProducersToOneGroup;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'Designer', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'FPC', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    AssertEquals(1, Projection.GroupCountInProducer(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC'));
    AssertEquals('alpha.pas', Projection.GroupFileNameInProducer(0, All,
      nil, 'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1',
      'P1', 'FPC'));
    AssertEquals(2, Projection.GroupEntryCountInProducer(0, All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC'));
    AssertEquals('alpha.pas (2)',
      Projection.GroupHeaderTextInProducer(0, All, nil, 'demo.lpi',
      'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1', 'FPC'));
    AssertEquals(1, Projection.GroupCountInProducer(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'Designer'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionProducerPlusProjectScopePlusContextCompose;
var
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
begin
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'Designer', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'FPC', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Units.Add('alpha.pas');
    AssertEquals(1, Projection.GroupCountInProducer(
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC'));
    AssertEquals('alpha.pas (1)',
      Projection.GroupHeaderTextInProducer(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC'));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.GroupedRowTextInProducer(0, 0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC'));
    AssertTrue(Projection.TryMemoLineInProducer(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', IsHeader, Mapped, MappedRow));
    AssertFalse('the producer entry line is an entry', IsHeader);
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(4, MappedRow);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionProducerTotalsHonorProducer;
var
  All: TCompilerDiagnosticSeverities;
  Errors: Integer;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Warnings: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'Designer', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'FPC', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.ProblemTotalsInProducer(All, nil, 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1', 'FPC', Errors,
      Warnings);
    AssertEquals(1, Errors);
    AssertEquals(1, Warnings);
    Projection.ProblemTotalsInProducer(All, nil, 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1', 'Designer', Errors,
      Warnings);
    AssertEquals(0, Errors);
    AssertEquals(1, Warnings);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionProducerMatchingIsCaseInsensitiveNotPrefix;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(8,4) Error: Second failure', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(5,1) Error: Third failure', Third));
    Projection.Add(First, 4, 'FPC', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'fpc', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'FPCX', 'demo.lpi', 'Debug', 'x86_64',
      'win64', 'win32', '', 'F1', 'P1');
    AssertEquals(1, Projection.GroupCountInProducer(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC'));
    AssertEquals('alpha.pas', Projection.GroupFileNameInProducer(0, All,
      nil, 'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1',
      'P1', 'FPC'));
    AssertEquals(2, Projection.GroupEntryCountInProducer(0, All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLifecycleNarrowsTwoLifetimesToOneGroup;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'FPC', 'Live', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'FPC', 'Build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    AssertEquals(1, Projection.GroupCountInLifecycle(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Build'));
    AssertEquals('alpha.pas', Projection.GroupFileNameInLifecycle(0, All,
      nil, 'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1',
      'P1', 'FPC', 'Build'));
    AssertEquals(2, Projection.GroupEntryCountInLifecycle(0, All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Build'));
    AssertEquals('alpha.pas (2)',
      Projection.GroupHeaderTextInLifecycle(0, All, nil, 'demo.lpi',
      'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1', 'FPC',
      'Build'));
    AssertEquals(1, Projection.GroupCountInLifecycle(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Live'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLifecyclePlusScopesCompose;
var
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
begin
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'Designer', 'Build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'FPC', 'Build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Units.Add('alpha.pas');
    AssertEquals(1, Projection.GroupCountInLifecycle(
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Build'));
    AssertEquals('alpha.pas (1)',
      Projection.GroupHeaderTextInLifecycle(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Build'));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.GroupedRowTextInLifecycle(0, 0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Build'));
    AssertTrue(Projection.TryMemoLineInLifecycle(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Units,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Build', IsHeader, Mapped, MappedRow));
    AssertFalse('the lifecycle entry line is an entry', IsHeader);
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(4, MappedRow);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLifecycleTotalsHonorLifecycle;
var
  All: TCompilerDiagnosticSeverities;
  Errors: Integer;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Warnings: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'FPC', 'Live', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'FPC', 'Build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.ProblemTotalsInLifecycle(All, nil, 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1', 'FPC', 'Build', Errors,
      Warnings);
    AssertEquals(1, Errors);
    AssertEquals(1, Warnings);
    Projection.ProblemTotalsInLifecycle(All, nil, 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1', 'FPC', 'Live', Errors,
      Warnings);
    AssertEquals(0, Errors);
    AssertEquals(1, Warnings);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLifecycleMatchingIsCaseInsensitiveNotPrefix;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(8,4) Error: Second failure', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(5,1) Error: Third failure', Third));
    Projection.Add(First, 4, 'FPC', 'Build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Second, 9, 'FPC', 'build', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    Projection.Add(Third, 12, 'FPC', 'Builder', 'demo.lpi', 'Debug',
      'x86_64', 'win64', 'win32', '', 'F1', 'P1');
    AssertEquals(1, Projection.GroupCountInLifecycle(All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Build'));
    AssertEquals('alpha.pas', Projection.GroupFileNameInLifecycle(0, All,
      nil, 'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1',
      'P1', 'FPC', 'Build'));
    AssertEquals(2, Projection.GroupEntryCountInLifecycle(0, All, nil,
      'demo.lpi', 'Debug', 'x86_64', 'win64', 'win32', '', 'F1', 'P1',
      'FPC', 'Build'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCollapseHidesEntriesKeepsHeadersAndCounts;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.IsGroupCollapsed('alpha.pas'));
    AssertFalse(Projection.IsGroupCollapsed('beta.pas'));
    AssertEquals(2, Projection.GroupCount(All));
    AssertEquals(2, Projection.GroupEntryCount(0, All));
    AssertEquals('alpha.pas (2) [+]', Projection.GroupHeaderText(0, All));
    AssertEquals('beta.pas (1)', Projection.GroupHeaderText(1, All));
    AssertTrue(Projection.TryMemoLine(0, All, IsHeader, Mapped,
      MappedRow));
    AssertTrue('collapsed alpha header stays', IsHeader);
    AssertTrue(Projection.TryMemoLine(1, All, IsHeader, Mapped,
      MappedRow));
    AssertTrue('beta header follows collapsed alpha', IsHeader);
    AssertTrue(Projection.TryMemoLine(2, All, IsHeader, Mapped,
      MappedRow));
    AssertFalse('beta entry stays visible', IsHeader);
    AssertEquals('beta.pas', Mapped.FileName);
    AssertEquals(9, MappedRow);
    AssertFalse('collapsed entries leave no fourth line',
      Projection.TryMemoLine(3, All, IsHeader, Mapped, MappedRow));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCollapseToggleRestoresExpandedMapping;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.ToggleMemoHeader(0, All));
    AssertFalse(Projection.IsGroupCollapsed('alpha.pas'));
    AssertEquals('alpha.pas (2)', Projection.GroupHeaderText(0, All));
    AssertTrue(Projection.TryMemoLine(1, All, IsHeader, Mapped,
      MappedRow));
    AssertFalse('expanded alpha entry returns', IsHeader);
    AssertEquals('alpha.pas', Mapped.FileName);
    AssertEquals(4, MappedRow);
    AssertFalse('toggling an entry line changes nothing',
      Projection.ToggleMemoHeader(1, All));
    AssertFalse(Projection.IsGroupCollapsed('alpha.pas'));
    AssertFalse('past the end toggles nothing',
      Projection.ToggleMemoHeader(5, All));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCollapseClearResetsCollapsedGroups;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.IsGroupCollapsed('alpha.pas'));
    Projection.Clear;
    AssertFalse(Projection.IsGroupCollapsed('alpha.pas'));
    AssertEquals(0, Projection.Count);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCollapseComposesWithProjectScopeAndMarksHeader;
var
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
begin
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Units.Add('alpha.pas');
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertEquals('alpha.pas (1) [+]',
      Projection.GroupHeaderTextInProject(0, ErrorsOnly, Units));
    AssertTrue(Projection.TryMemoLineInProject(0, ErrorsOnly, Units,
      IsHeader, Mapped, MappedRow));
    AssertTrue('collapsed scoped header stays', IsHeader);
    AssertFalse('collapsed scoped entries leave no second line',
      Projection.TryMemoLineInProject(1, ErrorsOnly, Units, IsHeader,
      Mapped, MappedRow));
    AssertTrue(Projection.ToggleMemoHeaderInProject(0, ErrorsOnly,
      Units));
    AssertFalse(Projection.IsGroupCollapsed('alpha.pas'));
    AssertEquals('alpha.pas (1)',
      Projection.GroupHeaderTextInProject(0, ErrorsOnly, Units));
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionBatchIdentityAssignsStageOrderSequence;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Identity: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
    AssertEquals(3, Projection.BatchIdentityAt(2));
    AssertTrue(Projection.TryMemoBatchIdentity(1, All, Identity));
    AssertEquals(1, Identity);
    AssertTrue(Projection.TryMemoBatchIdentity(2, All, Identity));
    AssertEquals(3, Identity);
    AssertTrue(Projection.TryMemoBatchIdentity(4, All, Identity));
    AssertEquals(2, Identity);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionBatchIdentitySurvivesFilterAndProjectScope;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Identity: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoBatchIdentity(1, ErrorsOnly, Identity));
    AssertEquals(1, Identity);
    AssertTrue(Projection.TryMemoBatchIdentityInProject(1, ErrorsOnly,
      Units, Identity));
    AssertEquals(1, Identity);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoBatchIdentity(2, All, Identity));
    AssertEquals(2, Identity);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionBatchIdentityHeadersAndPastEndReadZero;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Identity: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    AssertFalse(Projection.TryMemoBatchIdentity(0, All, Identity));
    AssertEquals(0, Identity);
    AssertFalse(Projection.TryMemoBatchIdentity(4, All, Identity));
    AssertEquals(0, Identity);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionBatchIdentityClearRestartsSequence;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4);
    AssertEquals(1, Projection.BatchIdentityAt(0));
    Projection.Clear;
    Projection.Add(Second, 9);
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(1, Projection.Count);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionStableIdentityAssignsDistinctValues;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertFalse('the first stable value is assigned',
      Projection.StableIdentityAt(0) = '');
    AssertFalse('the second stable value is assigned',
      Projection.StableIdentityAt(1) = '');
    AssertFalse('the third stable value is assigned',
      Projection.StableIdentityAt(2) = '');
    AssertTrue('distinct diagnostics own distinct stable values',
      (Projection.StableIdentityAt(0) <> Projection.StableIdentityAt(1))
      and (Projection.StableIdentityAt(0) <>
      Projection.StableIdentityAt(2)) and
      (Projection.StableIdentityAt(1) <> Projection.StableIdentityAt(2)));
    AssertTrue(Projection.TryMemoStableIdentity(1, All, Value));
    AssertEquals(Projection.StableIdentityAt(0), Value);
    AssertTrue(Projection.TryMemoStableIdentity(2, All, Value));
    AssertEquals(Projection.StableIdentityAt(2), Value);
    AssertTrue(Projection.TryMemoStableIdentity(4, All, Value));
    AssertEquals(Projection.StableIdentityAt(1), Value);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionStableIdentityRestageReproducesValue;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4);
    AssertEquals(1, Projection.BatchIdentityAt(0));
    Restaged := Projection.StableIdentityAt(0);
    Projection.Clear;
    Projection.Add(First, 9);
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals('restaging at a new row reproduces the stable value',
      Restaged, Projection.StableIdentityAt(0));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionStableIdentityDuplicateSharesValueWithTwoBatches;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4);
    Projection.Add(First, 9);
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
    AssertEquals('one content owns one stable value',
      Projection.StableIdentityAt(0), Projection.StableIdentityAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionStableIdentitySurvivesFilterScopeAndCollapse;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoStableIdentity(1, ErrorsOnly, Value));
    AssertEquals(Projection.StableIdentityAt(0), Value);
    AssertTrue(Projection.TryMemoStableIdentityInProject(1, ErrorsOnly,
      Units, Value));
    AssertEquals(Projection.StableIdentityAt(0), Value);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoStableIdentity(2, All, Value));
    AssertEquals(Projection.StableIdentityAt(1), Value);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionStableIdentityHeadersAndPastEndReadEmpty;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoStableIdentity(0, All, Value));
    AssertEquals('', Value);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoStableIdentity(4, All, Value));
    AssertEquals('', Value);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCodeParsesLeadingNumberInStageOrder;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Value: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: (5000) First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: (2001) Third warning', Third));
    AssertEquals('5000', First.Code);
    AssertEquals('', Second.Code);
    AssertEquals('2001', Third.Code);
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertEquals('5000', Projection.CodeAt(0));
    AssertEquals('', Projection.CodeAt(1));
    AssertEquals('2001', Projection.CodeAt(2));
    AssertTrue(Projection.TryMemoCode(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Value));
    AssertEquals('5000', Value);
    AssertTrue(Projection.TryMemoCode(4,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Value));
    AssertEquals('', Value);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCodeRowTextKeepsCodeInlineByteIdentical;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: (5000) First failure', First));
    AssertEquals('(5000) First failure', First.MessageText);
    Projection.Add(First, 4);
    AssertEquals('[Error] alpha.pas(3,2): (5000) First failure',
      Projection.RowText(0));
    AssertEquals('[Error] alpha.pas(3,2): (5000) First failure',
      Projection.FilteredRowText(0, All));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCodeAloneChangesStableValue;
var
  Coded: TCompilerDiagnostic;
  Plain: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: (5000) First failure', Coded));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', Plain));
    Projection.Add(Coded, 4);
    Projection.Add(Plain, 9);
    AssertTrue('code alone owns a distinct stable value',
      Projection.StableIdentityAt(0) <> Projection.StableIdentityAt(1));
    Restaged := Projection.StableIdentityAt(1);
    Projection.Clear;
    Projection.Add(Plain, 4);
    AssertEquals('a codeless restage keeps its pre-code stable value',
      Restaged, Projection.StableIdentityAt(0));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCodeSurvivesFilterScopeAndCollapse;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: (5000) First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: (2001) Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoCode(1, ErrorsOnly, Value));
    AssertEquals('5000', Value);
    AssertTrue(Projection.TryMemoCodeInProject(1, ErrorsOnly, Units,
      Value));
    AssertEquals('5000', Value);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoCode(2, All, Value));
    AssertEquals('', Value);
    AssertTrue(Projection.ToggleMemoHeader(0, All));
    AssertTrue(Projection.TryMemoCode(2, All, Value));
    AssertEquals('2001', Value);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionCodeHeadersAndPastEndReadEmpty;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: (5000) First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoCode(0, All, Value));
    AssertEquals('', Value);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoCode(4, All, Value));
    AssertEquals('', Value);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionOperationAssignsStageOrderWithLegacyEmpty;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Value: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    AssertEquals('op-41', Projection.OperationAt(0));
    AssertEquals('', Projection.OperationAt(1));
    AssertEquals('op-42', Projection.OperationAt(2));
    AssertTrue(Projection.TryMemoOperation(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Value));
    AssertEquals('op-41', Value);
    AssertTrue(Projection.TryMemoOperation(4,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Value));
    AssertEquals('', Value);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionOperationSurvivesFilterScopeAndCollapse;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoOperation(1, ErrorsOnly, Value));
    AssertEquals('op-41', Value);
    AssertTrue(Projection.TryMemoOperationInProject(1, ErrorsOnly, Units,
      Value));
    AssertEquals('op-41', Value);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoOperation(2, All, Value));
    AssertEquals('', Value);
    AssertTrue(Projection.ToggleMemoHeader(0, All));
    AssertTrue(Projection.TryMemoOperation(2, All, Value));
    AssertEquals('op-42', Value);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionOperationSharesStableAcrossOwners;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    AssertEquals('op-41', Projection.OperationAt(0));
    AssertEquals('op-42', Projection.OperationAt(1));
    AssertEquals('one content owns one stable value',
      Projection.StableIdentityAt(0), Projection.StableIdentityAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionOperationHeadersAndPastEndReadEmpty;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoOperation(0, All, Value));
    AssertEquals('', Value);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoOperation(4, All, Value));
    AssertEquals('', Value);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRangeEndDefaultsToStartInStageOrder;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  EndLine: Integer;
  EndColumn: Integer;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    AssertEquals(3, First.EndLine);
    AssertEquals(2, First.EndColumn);
    AssertEquals(8, Second.EndLine);
    AssertEquals(4, Second.EndColumn);
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertEquals(3, Projection.EndLineAt(0));
    AssertEquals(2, Projection.EndColumnAt(0));
    AssertEquals(8, Projection.EndLineAt(1));
    AssertEquals(4, Projection.EndColumnAt(1));
    AssertTrue(Projection.TryMemoRangeEnd(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal],
      EndLine, EndColumn));
    AssertEquals(3, EndLine);
    AssertEquals(2, EndColumn);
    AssertTrue(Projection.TryMemoRangeEnd(4,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal],
      EndLine, EndColumn));
    AssertEquals(8, EndLine);
    AssertEquals(4, EndColumn);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRangeRowTextKeepsNoRangeSuffix;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4);
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.RowText(0));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.FilteredRowText(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRangeSharesStableAcrossRestage;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: string;
  EndLine: Integer;
  EndColumn: Integer;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4);
    Restaged := Projection.StableIdentityAt(0);
    AssertTrue(Projection.TryMemoRangeEnd(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal],
      EndLine, EndColumn));
    AssertEquals(3, EndLine);
    AssertEquals(2, EndColumn);
    Projection.Clear;
    Projection.Add(First, 9);
    AssertEquals('restaging reproduces the stable value',
      Restaged, Projection.StableIdentityAt(0));
    AssertEquals(3, Projection.EndLineAt(0));
    AssertEquals(2, Projection.EndColumnAt(0));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRangeEndExcludedFromStableHash;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Second := First;
    Second.EndLine := 9;
    Second.EndColumn := 7;
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    AssertEquals('range end never feeds the stable hash',
      Projection.StableIdentityAt(0), Projection.StableIdentityAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRangeSurvivesFilterScopeAndCollapse;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  EndLine: Integer;
  EndColumn: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoRangeEnd(1, ErrorsOnly, EndLine, EndColumn));
    AssertEquals(3, EndLine);
    AssertEquals(2, EndColumn);
    AssertTrue(Projection.TryMemoRangeEndInProject(1, ErrorsOnly, Units,
      EndLine, EndColumn));
    AssertEquals(3, EndLine);
    AssertEquals(2, EndColumn);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoRangeEnd(2, All, EndLine, EndColumn));
    AssertEquals(8, EndLine);
    AssertEquals(4, EndColumn);
    AssertTrue(Projection.ToggleMemoHeader(0, All));
    AssertTrue(Projection.TryMemoRangeEnd(2, All, EndLine, EndColumn));
    AssertEquals(5, EndLine);
    AssertEquals(1, EndColumn);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRangeHeadersAndPastEndReadZero;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  EndLine: Integer;
  EndColumn: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    EndLine := -1;
    EndColumn := -1;
    AssertFalse(Projection.TryMemoRangeEnd(0, All, EndLine, EndColumn));
    AssertEquals(0, EndLine);
    AssertEquals(0, EndColumn);
    EndLine := -1;
    EndColumn := -1;
    AssertFalse(Projection.TryMemoRangeEnd(4, All, EndLine, EndColumn));
    AssertEquals(0, EndLine);
    AssertEquals(0, EndColumn);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRelatedDefaultsEmptyInStageOrder;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  FirstNote: TTyRelatedLocation;
  SecondNote: TTyRelatedLocation;
  ThirdNote: TTyRelatedLocation;
  Found: TTyRelatedLocation;
  Count: Integer;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    FirstNote.FileName := 'relone.pas';
    FirstNote.Line := 10;
    FirstNote.Column := 5;
    FirstNote.EndLine := 10;
    FirstNote.EndColumn := 9;
    FirstNote.MessageText := 'first note';
    SecondNote.FileName := 'reltwo.pas';
    SecondNote.Line := 20;
    SecondNote.Column := 1;
    SecondNote.EndLine := 20;
    SecondNote.EndColumn := 4;
    SecondNote.MessageText := 'second note';
    ThirdNote.FileName := 'relthree.pas';
    ThirdNote.Line := 30;
    ThirdNote.Column := 2;
    ThirdNote.EndLine := 30;
    ThirdNote.EndColumn := 6;
    ThirdNote.MessageText := 'third note';
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [FirstNote, SecondNote]);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [ThirdNote]);
    AssertEquals(2, Projection.RelatedLocationCountAt(0));
    AssertEquals(0, Projection.RelatedLocationCountAt(1));
    AssertEquals(1, Projection.RelatedLocationCountAt(2));
    AssertTrue(Projection.TryRelatedLocationAt(0, 0, Found));
    AssertEquals('relone.pas', Found.FileName);
    AssertEquals(10, Found.Line);
    AssertEquals(5, Found.Column);
    AssertTrue(Projection.TryRelatedLocationAt(0, 1, Found));
    AssertEquals('reltwo.pas', Found.FileName);
    AssertFalse(Projection.TryRelatedLocationAt(1, 0, Found));
    AssertTrue(Projection.TryMemoRelatedCount(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(2, Count);
    AssertTrue(Projection.TryMemoRelatedCount(4,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(0, Count);
    AssertTrue(Projection.TryMemoRelatedLocation(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], 0, Found));
    AssertEquals('relone.pas', Found.FileName);
    AssertEquals('first note', Found.MessageText);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRelatedRowTextKeepsNoRelatedSuffix;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Note: TTyRelatedLocation;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Note.FileName := 'relone.pas';
    Note.Line := 10;
    Note.Column := 5;
    Note.EndLine := 10;
    Note.EndColumn := 9;
    Note.MessageText := 'first note';
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [Note]);
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.RowText(0));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.FilteredRowText(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRelatedSharesStableAcrossRestage;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: string;
  Note: TTyRelatedLocation;
  Found: TTyRelatedLocation;
  Count: Integer;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Note.FileName := 'relone.pas';
    Note.Line := 10;
    Note.Column := 5;
    Note.EndLine := 10;
    Note.EndColumn := 9;
    Note.MessageText := 'first note';
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [Note]);
    Restaged := Projection.StableIdentityAt(0);
    AssertTrue(Projection.TryMemoRelatedCount(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(1, Count);
    Projection.Clear;
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [Note]);
    AssertEquals('restaging reproduces the stable value',
      Restaged, Projection.StableIdentityAt(0));
    AssertEquals(1, Projection.RelatedLocationCountAt(0));
    AssertTrue(Projection.TryRelatedLocationAt(0, 0, Found));
    AssertEquals('relone.pas', Found.FileName);
    AssertEquals(10, Found.Line);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRelatedExcludedFromStableHash;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  FirstNote: TTyRelatedLocation;
  SecondNote: TTyRelatedLocation;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    FirstNote.FileName := 'relone.pas';
    FirstNote.Line := 10;
    FirstNote.Column := 5;
    FirstNote.EndLine := 10;
    FirstNote.EndColumn := 9;
    FirstNote.MessageText := 'first note';
    SecondNote.FileName := 'reltwo.pas';
    SecondNote.Line := 20;
    SecondNote.Column := 1;
    SecondNote.EndLine := 20;
    SecondNote.EndColumn := 4;
    SecondNote.MessageText := 'second note';
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [FirstNote]);
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [FirstNote, SecondNote]);
    AssertEquals('related list never feeds the stable hash',
      Projection.StableIdentityAt(0), Projection.StableIdentityAt(1));
    AssertEquals(1, Projection.RelatedLocationCountAt(0));
    AssertEquals(2, Projection.RelatedLocationCountAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRelatedSurvivesFilterScopeAndCollapse;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  FirstNote: TTyRelatedLocation;
  SecondNote: TTyRelatedLocation;
  ThirdNote: TTyRelatedLocation;
  Found: TTyRelatedLocation;
  Count: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    FirstNote.FileName := 'relone.pas';
    FirstNote.Line := 10;
    FirstNote.Column := 5;
    FirstNote.EndLine := 10;
    FirstNote.EndColumn := 9;
    FirstNote.MessageText := 'first note';
    SecondNote.FileName := 'reltwo.pas';
    SecondNote.Line := 20;
    SecondNote.Column := 1;
    SecondNote.EndLine := 20;
    SecondNote.EndColumn := 4;
    SecondNote.MessageText := 'second note';
    ThirdNote.FileName := 'relthree.pas';
    ThirdNote.Line := 30;
    ThirdNote.Column := 2;
    ThirdNote.EndLine := 30;
    ThirdNote.EndColumn := 6;
    ThirdNote.MessageText := 'third note';
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [FirstNote, SecondNote]);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [ThirdNote]);
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoRelatedCount(1, ErrorsOnly, Count));
    AssertEquals(2, Count);
    AssertTrue(Projection.TryMemoRelatedLocation(1, ErrorsOnly, 0, Found));
    AssertEquals('relone.pas', Found.FileName);
    AssertTrue(Projection.TryMemoRelatedCountInProject(1, ErrorsOnly,
      Units, Count));
    AssertEquals(2, Count);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoRelatedCount(2, All, Count));
    AssertEquals(0, Count);
    AssertFalse(Projection.TryMemoRelatedLocation(2, All, 0, Found));
    AssertTrue(Projection.ToggleMemoHeader(0, All));
    AssertTrue(Projection.TryMemoRelatedCount(2, All, Count));
    AssertEquals(1, Count);
    AssertTrue(Projection.TryMemoRelatedLocation(2, All, 0, Found));
    AssertEquals('relthree.pas', Found.FileName);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionRelatedHeadersAndPastEndReadEmpty;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Note: TTyRelatedLocation;
  Found: TTyRelatedLocation;
  Count: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Note.FileName := 'relone.pas';
    Note.Line := 10;
    Note.Column := 5;
    Note.EndLine := 10;
    Note.EndColumn := 9;
    Note.MessageText := 'first note';
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [Note]);
    Projection.Add(Second, 9);
    Count := -1;
    AssertFalse(Projection.TryMemoRelatedCount(0, All, Count));
    AssertEquals(0, Count);
    Found.FileName := 'sentinel';
    Found.Line := -1;
    Found.Column := -1;
    Found.EndLine := -1;
    Found.EndColumn := -1;
    Found.MessageText := 'sentinel';
    AssertFalse(Projection.TryMemoRelatedLocation(0, All, 0, Found));
    AssertEquals('', Found.FileName);
    AssertEquals(0, Found.Line);
    AssertEquals(0, Found.Column);
    AssertEquals('', Found.MessageText);
    Count := -1;
    AssertFalse(Projection.TryMemoRelatedCount(4, All, Count));
    AssertEquals(0, Count);
    Found.FileName := 'sentinel';
    AssertFalse(Projection.TryMemoRelatedLocation(1, All, 5, Found));
    AssertEquals('', Found.FileName);
    AssertFalse(Projection.TryRelatedLocationAt(0, 5, Found));
    AssertFalse(Projection.TryRelatedLocationAt(5, 0, Found));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionTagsDefaultsEmptyInStageOrder;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Count: Integer;
  HasTag: Boolean;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['unused', 'slow']);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['slow']);
    AssertEquals(2, Projection.TagCountAt(0));
    AssertEquals(0, Projection.TagCountAt(1));
    AssertEquals(1, Projection.TagCountAt(2));
    AssertTrue(Projection.HasTagAt(0, 'unused'));
    AssertTrue(Projection.HasTagAt(0, 'slow'));
    AssertFalse(Projection.HasTagAt(0, 'missing'));
    AssertFalse(Projection.HasTagAt(1, 'slow'));
    AssertFalse(Projection.HasTagAt(0, 'UNUSED'));
    AssertTrue(Projection.TryMemoTagCount(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(2, Count);
    AssertTrue(Projection.TryMemoTagCount(4,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(0, Count);
    AssertTrue(Projection.TryMemoHasTag(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], 'unused',
      HasTag));
    AssertTrue(HasTag);
    AssertTrue(Projection.TryMemoHasTag(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], 'missing',
      HasTag));
    AssertFalse(HasTag);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionTagsRowTextKeepsNoTagSuffix;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['unused']);
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.RowText(0));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.FilteredRowText(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionTagsSharesStableAcrossRestage;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: string;
  Count: Integer;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['unused', 'slow']);
    Restaged := Projection.StableIdentityAt(0);
    AssertTrue(Projection.TryMemoTagCount(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(2, Count);
    Projection.Clear;
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['unused', 'slow']);
    AssertEquals('restaging reproduces the stable value',
      Restaged, Projection.StableIdentityAt(0));
    AssertEquals(2, Projection.TagCountAt(0));
    AssertTrue(Projection.HasTagAt(0, 'slow'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionTagsExcludedFromStableHash;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['unused']);
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['unused', 'slow']);
    AssertEquals('tags never feed the stable hash',
      Projection.StableIdentityAt(0), Projection.StableIdentityAt(1));
    AssertEquals(1, Projection.TagCountAt(0));
    AssertEquals(2, Projection.TagCountAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionTagsSurvivesFilterScopeAndCollapse;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  HasTag: Boolean;
  Count: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['unused', 'slow']);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['slow']);
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoTagCount(1, ErrorsOnly, Count));
    AssertEquals(2, Count);
    AssertTrue(Projection.TryMemoHasTag(1, ErrorsOnly, 'unused', HasTag));
    AssertTrue(HasTag);
    AssertTrue(Projection.TryMemoTagCountInProject(1, ErrorsOnly, Units,
      Count));
    AssertEquals(2, Count);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoTagCount(2, All, Count));
    AssertEquals(0, Count);
    AssertTrue(Projection.TryMemoHasTag(2, All, 'slow', HasTag));
    AssertFalse(HasTag);
    AssertTrue(Projection.ToggleMemoHeader(0, All));
    AssertTrue(Projection.TryMemoTagCount(2, All, Count));
    AssertEquals(1, Count);
    AssertTrue(Projection.TryMemoHasTag(2, All, 'slow', HasTag));
    AssertTrue(HasTag);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionTagsHeadersAndPastEndReadEmpty;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  HasTag: Boolean;
  Count: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], ['unused']);
    Projection.Add(Second, 9);
    Count := -1;
    AssertFalse(Projection.TryMemoTagCount(0, All, Count));
    AssertEquals(0, Count);
    HasTag := True;
    AssertFalse(Projection.TryMemoHasTag(0, All, 'unused', HasTag));
    AssertFalse(HasTag);
    Count := -1;
    AssertFalse(Projection.TryMemoTagCount(4, All, Count));
    AssertEquals(0, Count);
    HasTag := True;
    AssertTrue(Projection.TryMemoHasTag(1, All, 'missing', HasTag));
    AssertFalse('missing tag reads False', HasTag);
    AssertFalse(Projection.HasTagAt(0, 'missing'));
    AssertFalse(Projection.HasTagAt(5, 'unused'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFixesDefaultsEmptyInStageOrder;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Count: Integer;
  HasFix: Boolean;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['add uses', 'qualify name']);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['qualify name']);
    AssertEquals(2, Projection.FixCountAt(0));
    AssertEquals(0, Projection.FixCountAt(1));
    AssertEquals(1, Projection.FixCountAt(2));
    AssertTrue(Projection.HasFixAt(0, 'add uses'));
    AssertTrue(Projection.HasFixAt(0, 'qualify name'));
    AssertFalse(Projection.HasFixAt(0, 'missing'));
    AssertFalse(Projection.HasFixAt(1, 'qualify name'));
    AssertFalse(Projection.HasFixAt(0, 'ADD USES'));
    AssertTrue(Projection.TryMemoFixCount(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(2, Count);
    AssertTrue(Projection.TryMemoFixCount(4,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(0, Count);
    AssertTrue(Projection.TryMemoHasFix(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], 'add uses',
      HasFix));
    AssertTrue(HasFix);
    AssertTrue(Projection.TryMemoHasFix(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], 'missing',
      HasFix));
    AssertFalse(HasFix);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFixesRowTextKeepsNoFixSuffix;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['add uses']);
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.RowText(0));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.FilteredRowText(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFixesSharesStableAcrossRestage;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: string;
  Count: Integer;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['add uses', 'qualify name']);
    Restaged := Projection.StableIdentityAt(0);
    AssertTrue(Projection.TryMemoFixCount(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Count));
    AssertEquals(2, Count);
    Projection.Clear;
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['add uses', 'qualify name']);
    AssertEquals('restaging reproduces the stable value',
      Restaged, Projection.StableIdentityAt(0));
    AssertEquals(2, Projection.FixCountAt(0));
    AssertTrue(Projection.HasFixAt(0, 'qualify name'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFixesExcludedFromStableHash;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['add uses']);
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['add uses', 'qualify name']);
    AssertEquals('fixes never feed the stable hash',
      Projection.StableIdentityAt(0), Projection.StableIdentityAt(1));
    AssertEquals(1, Projection.FixCountAt(0));
    AssertEquals(2, Projection.FixCountAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFixesSurvivesFilterScopeAndCollapse;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  HasFix: Boolean;
  Count: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['add uses', 'qualify name']);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['qualify name']);
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoFixCount(1, ErrorsOnly, Count));
    AssertEquals(2, Count);
    AssertTrue(Projection.TryMemoHasFix(1, ErrorsOnly, 'add uses', HasFix));
    AssertTrue(HasFix);
    AssertTrue(Projection.TryMemoFixCountInProject(1, ErrorsOnly, Units,
      Count));
    AssertEquals(2, Count);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoFixCount(2, All, Count));
    AssertEquals(0, Count);
    AssertTrue(Projection.TryMemoHasFix(2, All, 'qualify name', HasFix));
    AssertFalse(HasFix);
    AssertTrue(Projection.ToggleMemoHeader(0, All));
    AssertTrue(Projection.TryMemoFixCount(2, All, Count));
    AssertEquals(1, Count);
    AssertTrue(Projection.TryMemoHasFix(2, All, 'qualify name', HasFix));
    AssertTrue(HasFix);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionFixesHeadersAndPastEndReadEmpty;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  HasFix: Boolean;
  Count: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], ['add uses']);
    Projection.Add(Second, 9);
    Count := -1;
    AssertFalse(Projection.TryMemoFixCount(0, All, Count));
    AssertEquals(0, Count);
    HasFix := True;
    AssertFalse(Projection.TryMemoHasFix(0, All, 'add uses', HasFix));
    AssertFalse(HasFix);
    Count := -1;
    AssertFalse(Projection.TryMemoFixCount(4, All, Count));
    AssertEquals(0, Count);
    HasFix := True;
    AssertTrue(Projection.TryMemoHasFix(1, All, 'missing', HasFix));
    AssertFalse('missing fix reads False', HasFix);
    AssertFalse(Projection.HasFixAt(0, 'missing'));
    AssertFalse(Projection.HasFixAt(5, 'add uses'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLiveSessionAssignsStageOrderWithLegacyEmpty;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Value: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41', [], [], [], 'live-doc-7');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42', [], [], [], 'live-batch-3');
    AssertEquals('live-doc-7', Projection.LiveSessionAt(0));
    AssertEquals('', Projection.LiveSessionAt(1));
    AssertEquals('live-batch-3', Projection.LiveSessionAt(2));
    AssertEquals('op-41', Projection.OperationAt(0));
    AssertEquals('', Projection.OperationAt(1));
    AssertTrue(Projection.TryMemoLiveSession(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Value));
    AssertEquals('live-doc-7', Value);
    AssertTrue(Projection.TryMemoLiveSession(4,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Value));
    AssertEquals('', Value);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLiveSessionRowTextKeepsNoSessionSuffix;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], [], 'live-doc-7');
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.RowText(0));
    AssertEquals('[Error] alpha.pas(3,2): First failure',
      Projection.FilteredRowText(0,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal]));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLiveSessionSharesStableAcrossRestage;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: string;
  Value: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], [], 'live-doc-7');
    Restaged := Projection.StableIdentityAt(0);
    AssertTrue(Projection.TryMemoLiveSession(1,
      [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal], Value));
    AssertEquals('live-doc-7', Value);
    Projection.Clear;
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], [], 'live-doc-7');
    AssertEquals('restaging reproduces the stable value',
      Restaged, Projection.StableIdentityAt(0));
    AssertEquals('live-doc-7', Projection.LiveSessionAt(0));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLiveSessionExcludedFromStableHash;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], [], 'live-doc-7');
    Projection.Add(First, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], [], 'live-batch-3');
    AssertEquals('live sessions never feed the stable hash',
      Projection.StableIdentityAt(0), Projection.StableIdentityAt(1));
    AssertEquals('live-doc-7', Projection.LiveSessionAt(0));
    AssertEquals('live-batch-3', Projection.LiveSessionAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLiveSessionSurvivesFilterScopeAndCollapse;
var
  All: TCompilerDiagnosticSeverities;
  ErrorsOnly: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
  Units: TStringList;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  ErrorsOnly := [cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  Units := TStringList.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], [], 'live-doc-7');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], [], 'live-batch-3');
    Units.Add('alpha.pas');
    AssertTrue(Projection.TryMemoLiveSession(1, ErrorsOnly, Value));
    AssertEquals('live-doc-7', Value);
    AssertTrue(Projection.TryMemoLiveSessionInProject(1, ErrorsOnly, Units,
      Value));
    AssertEquals('live-doc-7', Value);
    Projection.SetGroupCollapsed('alpha.pas', True);
    AssertTrue(Projection.TryMemoLiveSession(2, All, Value));
    AssertEquals('', Value);
    AssertTrue(Projection.ToggleMemoHeader(0, All));
    AssertTrue(Projection.TryMemoLiveSession(2, All, Value));
    AssertEquals('live-batch-3', Value);
  finally
    Units.Free;
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ProjectionLiveSessionHeadersAndPastEndReadEmpty;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [], [], [], 'live-doc-7');
    Projection.Add(Second, 9);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoLiveSession(0, All, Value));
    AssertEquals('', Value);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoLiveSession(4, All, Value));
    AssertEquals('', Value);
  finally
    Projection.Free;
  end;
end;

function QuickFixCasePath(const ARoot, AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(ARoot) + AName;
end;

function QuickFixSpan(AOffset, ALength: Integer; const AExpected,
  AReplacement: UnicodeString): TTyWorkspaceSpanEdit;
begin
  Result.Offset := AOffset;
  Result.Length := ALength;
  Result.ExpectedText := AExpected;
  Result.Replacement := AReplacement;
end;

function QuickFixSingleEdit(const APath: string; ABaseVersion: QWord;
  AOffset, ALength: Integer; const AExpected,
  AReplacement: UnicodeString): TTyWorkspaceEdit;
begin
  Result := Default(TTyWorkspaceEdit);
  SetLength(Result.Files, 1);
  Result.Files[0].Path := APath;
  Result.Files[0].BaseVersion := ABaseVersion;
  SetLength(Result.Files[0].Spans, 1);
  Result.Files[0].Spans[0] :=
    QuickFixSpan(AOffset, ALength, AExpected, AReplacement);
end;

procedure TDiagnosticTests.QuickFixPreviewReturnsBoundEditWithZeroWrites;
var
  DocumentIndex: Integer;
  Edit: TTyWorkspaceEdit;
  FailedPath: string;
  Preview: TTyWorkspaceEdit;
  Registry: TTyProblemQuickFixRegistry;
  Root: string;
  Store: TTyDocumentStore;
begin
  Root := CreateTestDirectory('tyfpcode quickfix ');
  Store := TTyDocumentStore.Create;
  Registry := TTyProblemQuickFixRegistry.Create;
  try
    WriteTestFile(QuickFixCasePath(Root, 'alpha.pas'), 'const X = 1;');
    DocumentIndex := Store.Open(QuickFixCasePath(Root, 'alpha.pas'));
    Edit := QuickFixSingleEdit(QuickFixCasePath(Root, 'alpha.pas'),
      Store.Documents[DocumentIndex].Version, 7, 1, 'X', 'Why');
    Registry.BindFixEdit('stable-alpha-1', 'rename-x', Edit);
    AssertTrue('preview finds the bound fix',
      Registry.TryPreviewFix('stable-alpha-1', 'rename-x', Preview));
    AssertEquals(1, Length(Preview.Files));
    AssertEquals(QuickFixCasePath(Root, 'alpha.pas'), Preview.Files[0].Path);
    AssertEquals(1, Length(Preview.Files[0].Spans));
    AssertEquals('Why', Preview.Files[0].Spans[0].Replacement);
    AssertEquals('const X = 1;',
      ReadTestFile(QuickFixCasePath(Root, 'alpha.pas')));
    AssertEquals('const X = 1;', Store.Documents[DocumentIndex].Text);
  finally
    Registry.Free;
    Store.Free;
    AssertTrue('The quickfix tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TDiagnosticTests.QuickFixApplyCommitsOnceThroughStore;
var
  DocumentIndex: Integer;
  FailedPath: string;
  Reason: string;
  Registry: TTyProblemQuickFixRegistry;
  Root: string;
  Store: TTyDocumentStore;
begin
  Root := CreateTestDirectory('tyfpcode quickfix ');
  Store := TTyDocumentStore.Create;
  Registry := TTyProblemQuickFixRegistry.Create;
  try
    WriteTestFile(QuickFixCasePath(Root, 'alpha.pas'), 'const X = 1;');
    DocumentIndex := Store.Open(QuickFixCasePath(Root, 'alpha.pas'));
    Registry.BindFixEdit('stable-alpha-1', 'rename-x',
      QuickFixSingleEdit(QuickFixCasePath(Root, 'alpha.pas'),
        Store.Documents[DocumentIndex].Version, 7, 1, 'X', 'Why'));
    AssertTrue('apply commits the bound fix',
      Registry.ApplyFix('stable-alpha-1', 'rename-x', Store, Reason));
    AssertEquals('', Reason);
    AssertEquals('const Why = 1;', Store.Documents[DocumentIndex].Text);
    AssertEquals('const X = 1;',
      ReadTestFile(QuickFixCasePath(Root, 'alpha.pas')));
  finally
    Registry.Free;
    Store.Free;
    AssertTrue('The quickfix tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TDiagnosticTests.QuickFixUnknownFixRefusesWithZeroWrites;
var
  DocumentIndex: Integer;
  FailedPath: string;
  Preview: TTyWorkspaceEdit;
  Reason: string;
  Registry: TTyProblemQuickFixRegistry;
  Root: string;
  Store: TTyDocumentStore;
begin
  Root := CreateTestDirectory('tyfpcode quickfix ');
  Store := TTyDocumentStore.Create;
  Registry := TTyProblemQuickFixRegistry.Create;
  try
    WriteTestFile(QuickFixCasePath(Root, 'alpha.pas'), 'const X = 1;');
    DocumentIndex := Store.Open(QuickFixCasePath(Root, 'alpha.pas'));
    Registry.BindFixEdit('stable-alpha-1', 'rename-x',
      QuickFixSingleEdit(QuickFixCasePath(Root, 'alpha.pas'),
        Store.Documents[DocumentIndex].Version, 7, 1, 'X', 'Why'));
    AssertFalse('preview misses an unknown fix',
      Registry.TryPreviewFix('stable-alpha-1', 'unknown-fix', Preview));
    AssertFalse('apply refuses an unknown fix',
      Registry.ApplyFix('stable-alpha-1', 'unknown-fix', Store, Reason));
    AssertTrue('the refusal names the fix', Reason <> '');
    AssertFalse('apply refuses an unknown stable identity',
      Registry.ApplyFix('stable-unknown-9', 'rename-x', Store, Reason));
    AssertTrue('the refusal names the missing binding', Reason <> '');
    AssertEquals('const X = 1;',
      ReadTestFile(QuickFixCasePath(Root, 'alpha.pas')));
    AssertEquals('const X = 1;', Store.Documents[DocumentIndex].Text);
  finally
    Registry.Free;
    Store.Free;
    AssertTrue('The quickfix tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TDiagnosticTests.QuickFixStaleVersionRefusesWithZeroWrites;
var
  DocumentIndex: Integer;
  FailedPath: string;
  Reason: string;
  Registry: TTyProblemQuickFixRegistry;
  Root: string;
  Store: TTyDocumentStore;
begin
  Root := CreateTestDirectory('tyfpcode quickfix ');
  Store := TTyDocumentStore.Create;
  Registry := TTyProblemQuickFixRegistry.Create;
  try
    WriteTestFile(QuickFixCasePath(Root, 'alpha.pas'), 'const X = 1;');
    DocumentIndex := Store.Open(QuickFixCasePath(Root, 'alpha.pas'));
    Registry.BindFixEdit('stable-alpha-1', 'rename-x',
      QuickFixSingleEdit(QuickFixCasePath(Root, 'alpha.pas'),
        Store.Documents[DocumentIndex].Version, 7, 1, 'X', 'Why'));
    Store.Documents[DocumentIndex].ReplaceText('const X = 2;');
    AssertFalse('apply refuses a stale base version',
      Registry.ApplyFix('stable-alpha-1', 'rename-x', Store, Reason));
    AssertTrue('the refusal names the stale file', Reason <> '');
    AssertEquals('const X = 2;', Store.Documents[DocumentIndex].Text);
    AssertEquals('const X = 1;',
      ReadTestFile(QuickFixCasePath(Root, 'alpha.pas')));
  finally
    Registry.Free;
    Store.Free;
    AssertTrue('The quickfix tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TDiagnosticTests.QuickFixOverlappingSpanRefusesWithZeroWrites;
var
  DocumentIndex: Integer;
  Edit: TTyWorkspaceEdit;
  FailedPath: string;
  Reason: string;
  Registry: TTyProblemQuickFixRegistry;
  Root: string;
  Store: TTyDocumentStore;
begin
  Root := CreateTestDirectory('tyfpcode quickfix ');
  Store := TTyDocumentStore.Create;
  Registry := TTyProblemQuickFixRegistry.Create;
  try
    WriteTestFile(QuickFixCasePath(Root, 'alpha.pas'), 'const XYZ = 1;');
    DocumentIndex := Store.Open(QuickFixCasePath(Root, 'alpha.pas'));
    Edit := Default(TTyWorkspaceEdit);
    SetLength(Edit.Files, 1);
    Edit.Files[0].Path := QuickFixCasePath(Root, 'alpha.pas');
    Edit.Files[0].BaseVersion := Store.Documents[DocumentIndex].Version;
    SetLength(Edit.Files[0].Spans, 2);
    Edit.Files[0].Spans[0] := QuickFixSpan(7, 2, 'XY', 'AB');
    Edit.Files[0].Spans[1] := QuickFixSpan(8, 2, 'YZ', 'BC');
    Registry.BindFixEdit('stable-alpha-1', 'overlap-fix', Edit);
    AssertFalse('apply refuses overlapping spans',
      Registry.ApplyFix('stable-alpha-1', 'overlap-fix', Store, Reason));
    AssertTrue('the refusal names the overlap', Reason <> '');
    AssertEquals('const XYZ = 1;', Store.Documents[DocumentIndex].Text);
    AssertEquals('const XYZ = 1;',
      ReadTestFile(QuickFixCasePath(Root, 'alpha.pas')));
  finally
    Registry.Free;
    Store.Free;
    AssertTrue('The quickfix tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TDiagnosticTests.QuickFixTwoStablesStayIndependent;
var
  AlphaIndex: Integer;
  BetaIndex: Integer;
  FailedPath: string;
  Preview: TTyWorkspaceEdit;
  Reason: string;
  Registry: TTyProblemQuickFixRegistry;
  Root: string;
  Store: TTyDocumentStore;
begin
  Root := CreateTestDirectory('tyfpcode quickfix ');
  Store := TTyDocumentStore.Create;
  Registry := TTyProblemQuickFixRegistry.Create;
  try
    WriteTestFile(QuickFixCasePath(Root, 'alpha.pas'), 'const X = 1;');
    WriteTestFile(QuickFixCasePath(Root, 'beta.pas'), 'const Y = 2;');
    AlphaIndex := Store.Open(QuickFixCasePath(Root, 'alpha.pas'));
    BetaIndex := Store.Open(QuickFixCasePath(Root, 'beta.pas'));
    Registry.BindFixEdit('stable-alpha-1', 'rename-x',
      QuickFixSingleEdit(QuickFixCasePath(Root, 'alpha.pas'),
        Store.Documents[AlphaIndex].Version, 7, 1, 'X', 'Why'));
    Registry.BindFixEdit('stable-beta-2', 'rename-y',
      QuickFixSingleEdit(QuickFixCasePath(Root, 'beta.pas'),
        Store.Documents[BetaIndex].Version, 7, 1, 'Y', 'Zed'));
    AssertTrue('apply commits the alpha fix',
      Registry.ApplyFix('stable-alpha-1', 'rename-x', Store, Reason));
    AssertEquals('const Why = 1;', Store.Documents[AlphaIndex].Text);
    AssertEquals('const Y = 2;', Store.Documents[BetaIndex].Text);
    AssertTrue('the beta preview survives the alpha commit',
      Registry.TryPreviewFix('stable-beta-2', 'rename-y', Preview));
    AssertEquals('Zed', Preview.Files[0].Spans[0].Replacement);
  finally
    Registry.Free;
    Store.Free;
    AssertTrue('The quickfix tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TDiagnosticTests.RetirementRemovesOnlyNamedOperationKeepingOthers;
var
  First: TCompilerDiagnostic;
  Fourth: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'gamma.pas(1,1) Error: Fourth failure', Fourth));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    Projection.Add(Fourth, 15, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41', [], [], [], 'live-doc-7');
    AssertEquals(2, Projection.RetireOperation('op-41'));
    AssertEquals(2, Projection.Count);
    AssertEquals('', Projection.OperationAt(0));
    AssertEquals('op-42', Projection.OperationAt(1));
    AssertEquals('beta.pas', Projection.DiagnosticAt(0).FileName);
    AssertEquals('alpha.pas', Projection.DiagnosticAt(1).FileName);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RetirementEmptyAndUnknownRemoveNothing;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    AssertEquals(0, Projection.RetireOperation(''));
    AssertEquals(0, Projection.RetireOperation('unknown-9'));
    AssertEquals(2, Projection.Count);
    AssertEquals('op-41', Projection.OperationAt(0));
    AssertEquals('', Projection.OperationAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RetirementPreservesBatchIdentitiesWithoutReuse;
var
  First: TCompilerDiagnostic;
  Fourth: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'gamma.pas(1,1) Error: Fourth failure', Fourth));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'delta.pas(2,2) Error: Restaged failure', Restaged));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    Projection.Add(Fourth, 15, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
    AssertEquals(3, Projection.BatchIdentityAt(2));
    AssertEquals(4, Projection.BatchIdentityAt(3));
    AssertEquals(2, Projection.RetireOperation('op-41'));
    AssertEquals(2, Projection.BatchIdentityAt(0));
    AssertEquals(3, Projection.BatchIdentityAt(1));
    Projection.Add(Restaged, 20, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-43');
    AssertEquals(5, Projection.BatchIdentityAt(2));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RetirementKeepsStableIdentitiesOfSurvivors;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  StableFirst: string;
  StableSecond: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    StableFirst := Projection.StableIdentityAt(0);
    StableSecond := Projection.StableIdentityAt(1);
    AssertEquals(1, Projection.RetireOperation('op-41'));
    AssertEquals(1, Projection.Count);
    AssertEquals(StableSecond, Projection.StableIdentityAt(0));
    AssertTrue(StableFirst <> StableSecond);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RetirementPrunesOnlyEmptiedCollapsedFiles;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    Projection.Add(Third, 9);
    Projection.SetGroupCollapsed('alpha.pas', True);
    Projection.SetGroupCollapsed('beta.pas', True);
    AssertEquals(1, Projection.RetireOperation('op-41'));
    AssertTrue(Projection.IsGroupCollapsed('beta.pas'));
    AssertEquals(2, Projection.Count);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RetirementKeepsHeadersWellFormedAfterRetire;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    AssertEquals(1, Projection.RetireOperation('op-41'));
    AssertEquals(1, Projection.Count);
    AssertTrue(Projection.TryMemoOperation(1, All, Value));
    AssertEquals('op-42', Value);
    AssertFalse(Projection.TryMemoOperation(0, All, Value));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RestageRebuildReplacesOnlyNamedBatchKeepingOthers;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    AssertEquals(1, Projection.RestageOperation('op-41',
      ['gamma.pas(1,1) Error: Fourth failure'], [15], 'FPC', 'Build', '',
      '', '', '', '', '', '', ''));
    AssertEquals(3, Projection.Count);
    AssertEquals('', Projection.OperationAt(0));
    AssertEquals('op-42', Projection.OperationAt(1));
    AssertEquals('op-41', Projection.OperationAt(2));
    AssertEquals('beta.pas', Projection.DiagnosticAt(0).FileName);
    AssertEquals('alpha.pas', Projection.DiagnosticAt(1).FileName);
    AssertEquals('gamma.pas', Projection.DiagnosticAt(2).FileName);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RestageEmptyRestagesNothing;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    AssertEquals(0, Projection.RestageOperation('',
      ['gamma.pas(1,1) Error: Fourth failure'], [15], 'FPC', 'Build', '',
      '', '', '', '', '', '', ''));
    AssertEquals(2, Projection.Count);
    AssertEquals('op-41', Projection.OperationAt(0));
    AssertEquals('', Projection.OperationAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RestageUnknownStagesFreshRowsWhileRetiringNothing;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    AssertEquals(0, Projection.RestageOperation('unknown-9',
      ['gamma.pas(1,1) Error: Fourth failure'], [15], 'FPC', 'Build', '',
      '', '', '', '', '', '', ''));
    AssertEquals(3, Projection.Count);
    AssertEquals('op-41', Projection.OperationAt(0));
    AssertEquals('', Projection.OperationAt(1));
    AssertEquals('unknown-9', Projection.OperationAt(2));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RestagePreservesBatchIdentitiesWithoutReuse;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
    AssertEquals(3, Projection.BatchIdentityAt(2));
    AssertEquals(1, Projection.RestageOperation('op-41',
      ['gamma.pas(1,1) Error: Fourth failure'], [15], 'FPC', 'Build', '',
      '', '', '', '', '', '', ''));
    AssertEquals(2, Projection.BatchIdentityAt(0));
    AssertEquals(3, Projection.BatchIdentityAt(1));
    AssertEquals(4, Projection.BatchIdentityAt(2));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RestageKeepsStableIdentitiesOfSurvivors;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  StableSecond: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    StableSecond := Projection.StableIdentityAt(1);
    AssertEquals(1, Projection.RestageOperation('op-41',
      ['gamma.pas(1,1) Error: Fourth failure'], [15], 'FPC', 'Build', '',
      '', '', '', '', '', '', ''));
    AssertEquals(2, Projection.Count);
    AssertEquals(StableSecond, Projection.StableIdentityAt(0));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RestagePrunesOnlyEmptiedCollapsedFiles;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    Projection.Add(Third, 9);
    Projection.SetGroupCollapsed('alpha.pas', True);
    Projection.SetGroupCollapsed('beta.pas', True);
    AssertEquals(1, Projection.RestageOperation('op-41',
      ['gamma.pas(1,1) Error: Fourth failure'], [15], 'FPC', 'Build', '',
      '', '', '', '', '', '', ''));
    AssertTrue(Projection.IsGroupCollapsed('beta.pas'));
    AssertEquals(3, Projection.Count);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.RestageKeepsHeadersWellFormedAfterRestage;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    AssertEquals(1, Projection.RestageOperation('op-41',
      ['gamma.pas(1,1) Error: Fourth failure'], [15], 'FPC', 'Build', '',
      '', '', '', '', '', '', ''));
    AssertEquals(2, Projection.Count);
    AssertTrue(Projection.TryMemoOperation(3, All, Value));
    AssertEquals('op-41', Value);
    AssertFalse(Projection.TryMemoOperation(0, All, Value));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.OwnerGenerationRemovesOnlyNamedPairKeepingOthers;
var
  Eighth: TCompilerDiagnostic;
  Fifth: TCompilerDiagnostic;
  First: TCompilerDiagnostic;
  Fourth: TCompilerDiagnostic;
  Ninth: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Seventh: TCompilerDiagnostic;
  Sixth: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'gamma.pas(1,1) Error: Fourth failure', Fourth));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'delta.pas(2,2) Error: Fifth failure', Fifth));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'epsilon.pas(3,3) Error: Sixth failure', Sixth));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'zeta.pas(4,4) Error: Seventh failure', Seventh));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'eta.pas(5,5) Error: Eighth failure', Eighth));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'theta.pas(6,6) Error: Ninth failure', Ninth));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    Projection.Add(Fourth, 15, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41', [], [], [], 'live-doc-7');
    Projection.Add(Fifth, 20, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'other-41');
    Projection.Add(Sixth, 21, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'live-1', [], [], [], 'live-batch-3');
    Projection.Add(Seventh, 22, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op');
    Projection.Add(Eighth, 23, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-0');
    Projection.Add(Ninth, 24, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-x');
    AssertEquals(9, Projection.Count);
    AssertEquals(2, Projection.RetireOwnerGeneration('op', 41));
    AssertEquals(7, Projection.Count);
    AssertEquals('', Projection.OperationAt(0));
    AssertEquals('op-42', Projection.OperationAt(1));
    AssertEquals('other-41', Projection.OperationAt(2));
    AssertEquals('live-1', Projection.OperationAt(3));
    AssertEquals('op', Projection.OperationAt(4));
    AssertEquals('op-0', Projection.OperationAt(5));
    AssertEquals('op-x', Projection.OperationAt(6));
    AssertEquals('beta.pas', Projection.DiagnosticAt(0).FileName);
    AssertEquals('alpha.pas', Projection.DiagnosticAt(1).FileName);
    AssertEquals('delta.pas', Projection.DiagnosticAt(2).FileName);
    AssertEquals('epsilon.pas', Projection.DiagnosticAt(3).FileName);
    AssertEquals('zeta.pas', Projection.DiagnosticAt(4).FileName);
    AssertEquals('eta.pas', Projection.DiagnosticAt(5).FileName);
    AssertEquals('theta.pas', Projection.DiagnosticAt(6).FileName);
    AssertEquals('live-batch-3', Projection.LiveSessionAt(3));
    AssertEquals('', Projection.LiveSessionAt(0));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.OwnerGenerationEmptyAndUnknownRemoveNothing;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    AssertEquals(0, Projection.RetireOwnerGeneration('', 41));
    AssertEquals(0, Projection.RetireOwnerGeneration('unknown', 9));
    AssertEquals(0, Projection.RetireOwnerGeneration('op', 0));
    AssertEquals(0, Projection.RetireOwnerGeneration('op', -1));
    AssertEquals(2, Projection.Count);
    AssertEquals('op-41', Projection.OperationAt(0));
    AssertEquals('', Projection.OperationAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.OwnerGenerationPreservesBatchIdentitiesWithoutReuse;
var
  First: TCompilerDiagnostic;
  Fourth: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Restaged: TCompilerDiagnostic;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Third));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'gamma.pas(1,1) Error: Fourth failure', Fourth));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'delta.pas(2,2) Error: Restaged failure', Restaged));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9);
    Projection.Add(Third, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    Projection.Add(Fourth, 15, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
    AssertEquals(3, Projection.BatchIdentityAt(2));
    AssertEquals(4, Projection.BatchIdentityAt(3));
    AssertEquals(2, Projection.RetireOwnerGeneration('op', 41));
    AssertEquals(2, Projection.BatchIdentityAt(0));
    AssertEquals(3, Projection.BatchIdentityAt(1));
    Projection.Add(Restaged, 20, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-43');
    AssertEquals(5, Projection.BatchIdentityAt(2));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.OwnerGenerationKeepsStableIdentitiesOfSurvivors;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  StableFirst: string;
  StableSecond: string;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    StableFirst := Projection.StableIdentityAt(0);
    StableSecond := Projection.StableIdentityAt(1);
    AssertEquals(1, Projection.RetireOwnerGeneration('op', 41));
    AssertEquals(1, Projection.Count);
    AssertEquals(StableSecond, Projection.StableIdentityAt(0));
    AssertTrue(StableFirst <> StableSecond);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.OwnerGenerationPrunesOnlyEmptiedCollapsedFiles;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(5,1) Warning: Third warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Third));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 12, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Third, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    Projection.SetGroupCollapsed('alpha.pas', True);
    Projection.SetGroupCollapsed('beta.pas', True);
    AssertEquals(2, Projection.RetireOwnerGeneration('op', 41));
    AssertFalse(Projection.IsGroupCollapsed('alpha.pas'));
    AssertTrue(Projection.IsGroupCollapsed('beta.pas'));
    AssertEquals(1, Projection.Count);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.OwnerGenerationKeepsHeadersWellFormedAfterRetire;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Value: string;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'beta.pas(8,4) Warning: Second warning', Second));
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-41');
    Projection.Add(Second, 9, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', 'op-42');
    AssertEquals(1, Projection.RetireOwnerGeneration('op', 41));
    AssertEquals(1, Projection.Count);
    AssertEquals(1, Projection.GroupCount(All));
    AssertEquals('beta.pas (1)', Projection.GroupHeaderText(0, All));
    AssertTrue(Projection.TryMemoOperation(1, All, Value));
    AssertEquals('op-42', Value);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoOperation(0, All, Value));
    AssertEquals('', Value);
    Value := 'sentinel';
    AssertFalse(Projection.TryMemoOperation(2, All, Value));
    AssertEquals('', Value);
    AssertFalse(Projection.TryMemoLine(2, All, IsHeader, Mapped,
      MappedRow));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.TargetMappingGroupsUnderLocalWhileRawKeepsTarget;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'local/gamma.pas(1,1) Error: Third failure', Third));
    Projection.SetTargetMapping('/target/build/', 'D:/local/build/');
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertEquals(3, Projection.Count);
    AssertEquals('D:/local/build/alpha.pas',
      Projection.DiagnosticAt(0).FileName);
    AssertEquals('D:/local/build/beta.pas',
      Projection.DiagnosticAt(1).FileName);
    AssertEquals('local/gamma.pas', Projection.DiagnosticAt(2).FileName);
    AssertEquals('/target/build/alpha.pas(3,2) Error: First failure',
      Projection.DiagnosticAt(0).RawLine);
    AssertEquals('/target/build/beta.pas(8,4) Warning: Second warning',
      Projection.DiagnosticAt(1).RawLine);
    AssertEquals(3, Projection.GroupCount(All));
    AssertEquals('D:/local/build/alpha.pas',
      Projection.GroupFileName(0, All));
    AssertEquals('D:/local/build/beta.pas',
      Projection.GroupFileName(1, All));
    AssertEquals('local/gamma.pas', Projection.GroupFileName(2, All));
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
    AssertEquals(3, Projection.BatchIdentityAt(2));
    AssertEquals('D:/local/build/alpha.pas',
      Projection.MapTargetPath('/target/build/alpha.pas'));
    AssertEquals('local/gamma.pas',
      Projection.MapTargetPath('local/gamma.pas'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.TargetMappingEmptyAndUnmappedStageUnchanged;
var
  First: TCompilerDiagnostic;
  Fourth: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/gamma.pas(1,1) Error: Third failure', Third));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build2/other.pas(2,2) Error: Near prefix', Fourth));
    Projection.Add(First, 4);
    AssertEquals('/target/build/alpha.pas',
      Projection.DiagnosticAt(0).FileName);
    Projection.SetTargetMapping('', 'D:/local/build/');
    Projection.Add(Second, 9);
    AssertEquals('/target/build/beta.pas',
      Projection.DiagnosticAt(1).FileName);
    Projection.SetTargetMapping('/target/build/', '');
    Projection.Add(Third, 12);
    AssertEquals('/target/build/gamma.pas',
      Projection.DiagnosticAt(2).FileName);
    Projection.SetTargetMapping('/target/build/', 'D:/local/build/');
    Projection.Add(Fourth, 15);
    AssertEquals('/target/build2/other.pas',
      Projection.DiagnosticAt(3).FileName);
    AssertEquals('/target/build2/other.pas',
      Projection.MapTargetPath('/target/build2/other.pas'));
    AssertEquals('/other/x.pas',
      Projection.MapTargetPath('/other/x.pas'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.TargetMappingClearRestoresIdentityWithoutRewritingHistory;
var
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/delta.pas(5,1) Warning: Fourth warning', Second));
    Projection.SetTargetMapping('/target/build/', 'D:/local/build/');
    Projection.Add(First, 4);
    AssertEquals('D:/local/build/alpha.pas',
      Projection.DiagnosticAt(0).FileName);
    Projection.ClearTargetMapping;
    Projection.Add(Second, 9);
    AssertEquals(2, Projection.Count);
    AssertEquals('D:/local/build/alpha.pas',
      Projection.DiagnosticAt(0).FileName);
    AssertEquals('/target/build/delta.pas',
      Projection.DiagnosticAt(1).FileName);
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
    AssertEquals('/target/build/delta.pas',
      Projection.MapTargetPath('/target/build/delta.pas'));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.TargetMappingMapsRelatedLocationsWithEntry;
var
  First: TCompilerDiagnostic;
  Found: TTyRelatedLocation;
  MappedNote: TTyRelatedLocation;
  PlainNote: TTyRelatedLocation;
  Projection: TTyProblemsProjection;
begin
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/alpha.pas(3,2) Error: First failure', First));
    MappedNote.FileName := '/target/build/relone.pas';
    MappedNote.Line := 10;
    MappedNote.Column := 5;
    MappedNote.EndLine := 10;
    MappedNote.EndColumn := 9;
    MappedNote.MessageText := 'first note';
    PlainNote.FileName := 'unmapped.pas';
    PlainNote.Line := 20;
    PlainNote.Column := 1;
    PlainNote.EndLine := 20;
    PlainNote.EndColumn := 4;
    PlainNote.MessageText := 'second note';
    Projection.SetTargetMapping('/target/build/', 'D:/local/build/');
    Projection.Add(First, 4, 'FPC', 'Build', '', '', '', '', '', '',
      '', '', '', [MappedNote, PlainNote]);
    AssertEquals('D:/local/build/alpha.pas',
      Projection.DiagnosticAt(0).FileName);
    AssertEquals('/target/build/alpha.pas(3,2) Error: First failure',
      Projection.DiagnosticAt(0).RawLine);
    AssertEquals(2, Projection.RelatedLocationCountAt(0));
    AssertTrue(Projection.TryRelatedLocationAt(0, 0, Found));
    AssertEquals('D:/local/build/relone.pas', Found.FileName);
    AssertTrue(Projection.TryRelatedLocationAt(0, 1, Found));
    AssertEquals('unmapped.pas', Found.FileName);
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.TargetMappingPreservesBatchAndStableFollowsLocal;
var
  LocalDirect: TCompilerDiagnostic;
  Mapped: TTyProblemsProjection;
  Plain: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Target: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  Mapped := TTyProblemsProjection.Create;
  Plain := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/alpha.pas(3,2) Error: First failure', Target));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/beta.pas(8,4) Warning: Second warning', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'local/gamma.pas(1,1) Error: Third failure', Third));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'D:/local/build/alpha.pas(3,2) Error: First failure', LocalDirect));
    Mapped.SetTargetMapping('/target/build/', 'D:/local/build/');
    Mapped.Add(Target, 4);
    Mapped.Add(Second, 9);
    Mapped.Add(Third, 12);
    AssertEquals(1, Mapped.BatchIdentityAt(0));
    AssertEquals(2, Mapped.BatchIdentityAt(1));
    AssertEquals(3, Mapped.BatchIdentityAt(2));
    Plain.Add(LocalDirect, 4);
    AssertEquals(Plain.StableIdentityAt(0), Mapped.StableIdentityAt(0));
  finally
    Mapped.Free;
    Plain.Free;
  end;
end;

procedure TDiagnosticTests.TargetMappingKeepsHeadersWellFormedAfterMapping;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  IsHeader: Boolean;
  Mapped: TCompilerDiagnostic;
  MappedRow: Integer;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Value: Integer;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/alpha.pas(3,2) Error: First failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '/target/build/beta.pas(8,4) Warning: Second warning', Second));
    Projection.SetTargetMapping('/target/build/', 'D:/local/build/');
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    AssertEquals(2, Projection.GroupCount(All));
    AssertEquals('D:/local/build/alpha.pas (1)',
      Projection.GroupHeaderText(0, All));
    AssertEquals('D:/local/build/beta.pas (1)',
      Projection.GroupHeaderText(1, All));
    Projection.SetGroupCollapsed('D:/local/build/alpha.pas', True);
    AssertTrue(
      Projection.IsGroupCollapsed('D:/local/build/alpha.pas'));
    AssertFalse(
      Projection.IsGroupCollapsed('/target/build/alpha.pas'));
    AssertTrue(Projection.TryMemoBatchIdentity(2, All, Value));
    AssertEquals(2, Value);
    Value := 0;
    AssertFalse(Projection.TryMemoBatchIdentity(0, All, Value));
    AssertEquals(0, Value);
    AssertFalse(Projection.TryMemoLine(3, All, IsHeader, Mapped,
      MappedRow));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.ColonGccParsesSeverityWithProducer;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'main.c:12:5: error: unknown identifier', Diagnostic));
  AssertEquals('main.c', Diagnostic.FileName);
  AssertEquals(12, Diagnostic.Line);
  AssertEquals(5, Diagnostic.Column);
  AssertEquals(Ord(cdsError), Ord(Diagnostic.Severity));
  AssertEquals('unknown identifier', Diagnostic.MessageText);
  AssertEquals('GCC', Diagnostic.Producer);
  AssertEquals('main.c:12:5: error: unknown identifier', Diagnostic.RawLine);
  AssertEquals(12, Diagnostic.EndLine);
  AssertEquals(5, Diagnostic.EndColumn);
end;

procedure TDiagnosticTests.ColonGccSeverityIsCaseInsensitive;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'driver.pas:9:2: WARNING: shadowing', Diagnostic));
  AssertEquals('driver.pas', Diagnostic.FileName);
  AssertEquals(9, Diagnostic.Line);
  AssertEquals(2, Diagnostic.Column);
  AssertEquals(Ord(cdsWarning), Ord(Diagnostic.Severity));
  AssertEquals('shadowing', Diagnostic.MessageText);
  AssertEquals('GCC', Diagnostic.Producer);
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'util.c:7: note: expanded here', Diagnostic));
  AssertEquals('util.c', Diagnostic.FileName);
  AssertEquals(7, Diagnostic.Line);
  AssertEquals(1, Diagnostic.Column);
  AssertEquals(Ord(cdsNote), Ord(Diagnostic.Severity));
  AssertEquals('expanded here', Diagnostic.MessageText);
  AssertEquals('GCC', Diagnostic.Producer);
end;

procedure TDiagnosticTests.ColonMakeBareDefaultsErrorWithColumnOne;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'Makefile:14: missing separator', Diagnostic));
  AssertEquals('Makefile', Diagnostic.FileName);
  AssertEquals(14, Diagnostic.Line);
  AssertEquals(1, Diagnostic.Column);
  AssertEquals(Ord(cdsError), Ord(Diagnostic.Severity));
  AssertEquals('missing separator', Diagnostic.MessageText);
  AssertEquals('Make', Diagnostic.Producer);
  AssertEquals('Makefile:14: missing separator', Diagnostic.RawLine);
end;

procedure TDiagnosticTests.ColonMakeWithColumnParsesFileLineColumn;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'main.pas:10:3: Identifier not found', Diagnostic));
  AssertEquals('main.pas', Diagnostic.FileName);
  AssertEquals(10, Diagnostic.Line);
  AssertEquals(3, Diagnostic.Column);
  AssertEquals(Ord(cdsError), Ord(Diagnostic.Severity));
  AssertEquals('Identifier not found', Diagnostic.MessageText);
  AssertEquals('Make', Diagnostic.Producer);
end;

procedure TDiagnosticTests.ColonDrivePrefixStaysIntact;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'C:/work/util.c:21:4: error: bad token', Diagnostic));
  AssertEquals('C:/work/util.c', Diagnostic.FileName);
  AssertEquals(21, Diagnostic.Line);
  AssertEquals(4, Diagnostic.Column);
  AssertEquals(Ord(cdsError), Ord(Diagnostic.Severity));
  AssertEquals('GCC', Diagnostic.Producer);
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'D:/work/Makefile:3: recipe failed', Diagnostic));
  AssertEquals('D:/work/Makefile', Diagnostic.FileName);
  AssertEquals(3, Diagnostic.Line);
  AssertEquals(1, Diagnostic.Column);
  AssertEquals(Ord(cdsError), Ord(Diagnostic.Severity));
  AssertEquals('Make', Diagnostic.Producer);
end;

procedure TDiagnosticTests.ColonRejectsUnknownSeverityAndBadLocations;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'Free Pascal Compiler version 3.2.2', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'util.c:0:1: error: zero line', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'util.c:1:0: error: zero column', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'util.c:1:2: bogus: unknown severity', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'util.c:1:2: error:', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'Makefile:0: missing separator', Diagnostic));
end;

procedure TDiagnosticTests.ColonProjectionGroupsLikeFpc;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
  Third: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'hello.lpr(3,2) Error: FPC failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'main.c:12:5: error: unknown identifier', Second));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'Makefile:14: missing separator', Third));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    Projection.Add(Third, 12);
    AssertEquals(3, Projection.GroupCount(All));
    AssertEquals('hello.lpr (1)', Projection.GroupHeaderText(0, All));
    AssertEquals('main.c (1)', Projection.GroupHeaderText(1, All));
    AssertEquals('Makefile (1)', Projection.GroupHeaderText(2, All));
    AssertEquals(3, Projection.FilteredCount([cdsError]));
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
    AssertEquals(3, Projection.BatchIdentityAt(2));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.HeapTrcFrameParsesFileLineWithWarning;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    '  $00401A2E  main,  line 28 of heapleak.pas', Diagnostic));
  AssertEquals('heapleak.pas', Diagnostic.FileName);
  AssertEquals(28, Diagnostic.Line);
  AssertEquals(1, Diagnostic.Column);
  AssertEquals(Ord(cdsWarning), Ord(Diagnostic.Severity));
  AssertEquals('HeapTrc', Diagnostic.Producer);
  AssertEquals('  $00401A2E  main,  line 28 of heapleak.pas',
    Diagnostic.RawLine);
  AssertEquals('', Diagnostic.Code);
  AssertEquals(28, Diagnostic.EndLine);
  AssertEquals(1, Diagnostic.EndColumn);
end;

procedure TDiagnosticTests.HeapTrcAbsoluteFrameKeepsDrivePath;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    '  $00401A2E  main,  line 28 of C:/work/heapleak.pas', Diagnostic));
  AssertEquals('C:/work/heapleak.pas', Diagnostic.FileName);
  AssertEquals(28, Diagnostic.Line);
  AssertEquals(Ord(cdsWarning), Ord(Diagnostic.Severity));
  AssertEquals('HeapTrc', Diagnostic.Producer);
end;

procedure TDiagnosticTests.HeapTrcRejectsAddressOnlyHeadersAndBadLocations;
var
  Diagnostic: TCompilerDiagnostic;
begin
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    '  $0040163B', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'Call trace for block $0040A080 size 12', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    '  $00401A2E  main,  line 0 of heapleak.pas', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    '  $00401A2E  main,  line x of heapleak.pas', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    '  $00401A2E  main,  line 28 of ', Diagnostic));
  AssertFalse(TCompilerDiagnosticParser.TryParse(
    'see foo line 5 of bar', Diagnostic));
end;

procedure TDiagnosticTests.HeapTrcProjectionGroupsLikeFpc;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'hello.lpr(3,2) Error: FPC failure', First));
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      '  $00401A2E  main,  line 28 of heapleak.pas', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    AssertEquals(2, Projection.GroupCount(All));
    AssertEquals('hello.lpr (1)', Projection.GroupHeaderText(0, All));
    AssertEquals('heapleak.pas (1)', Projection.GroupHeaderText(1, All));
    AssertEquals(1, Projection.FilteredCount([cdsError]));
    AssertEquals(1, Projection.FilteredCount([cdsWarning]));
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
  finally
    Projection.Free;
  end;
end;

procedure TDiagnosticTests.GenericMatcherParsesFourGroupsWithError;
var
  Diagnostic: TCompilerDiagnostic;
  Matcher: TGenericProblemMatcher;
begin
  Matcher := TGenericProblemMatcher.Create('([^:]+):(\d+):(\d+):\s+(.*)');
  try
    AssertTrue(Matcher.IsValid);
    AssertTrue(Matcher.TryMatch('tool.pas:9:2: custom failure', Diagnostic));
    AssertEquals('tool.pas', Diagnostic.FileName);
    AssertEquals(9, Diagnostic.Line);
    AssertEquals(2, Diagnostic.Column);
    AssertEquals(Ord(cdsError), Ord(Diagnostic.Severity));
    AssertEquals('custom failure', Diagnostic.MessageText);
    AssertEquals('Generic', Diagnostic.Producer);
    AssertEquals('tool.pas:9:2: custom failure', Diagnostic.RawLine);
    AssertEquals('', Diagnostic.Code);
    AssertEquals(9, Diagnostic.EndLine);
    AssertEquals(2, Diagnostic.EndColumn);
  finally
    Matcher.Free;
  end;
end;

procedure TDiagnosticTests.GenericMatcherShortFormDefaultsColumnOne;
var
  Diagnostic: TCompilerDiagnostic;
  Matcher: TGenericProblemMatcher;
begin
  Matcher := TGenericProblemMatcher.Create('(\S+)\((\d+)\):\s+(.*)');
  try
    AssertTrue(Matcher.IsValid);
    AssertTrue(Matcher.TryMatch('other.pas(4): short form', Diagnostic));
    AssertEquals('other.pas', Diagnostic.FileName);
    AssertEquals(4, Diagnostic.Line);
    AssertEquals(1, Diagnostic.Column);
    AssertEquals(Ord(cdsError), Ord(Diagnostic.Severity));
    AssertEquals('short form', Diagnostic.MessageText);
    AssertEquals('Generic', Diagnostic.Producer);
  finally
    Matcher.Free;
  end;
end;

procedure TDiagnosticTests.GenericMatcherMalformedDegradesWithReason;
var
  Diagnostic: TCompilerDiagnostic;
  Matcher: TGenericProblemMatcher;
begin
  Matcher := TGenericProblemMatcher.Create('([{)');
  try
    AssertFalse(Matcher.IsValid);
    AssertTrue(Matcher.ErrorReason <> '');
    AssertFalse(Matcher.TryMatch('tool.pas:9:2: custom failure', Diagnostic));
  finally
    Matcher.Free;
  end;
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'hello.lpr(3,2) Error: FPC failure', Diagnostic));
end;

procedure TDiagnosticTests.GenericMatcherRejectsBadLocations;
var
  Diagnostic: TCompilerDiagnostic;
  Matcher: TGenericProblemMatcher;
begin
  Matcher := TGenericProblemMatcher.Create('([^:]+):(\d+):(\d+):\s+(.*)');
  try
    AssertTrue(Matcher.IsValid);
    AssertFalse(Matcher.TryMatch('tool.pas:0:2: zero line', Diagnostic));
    AssertFalse(Matcher.TryMatch('tool.pas:1:0: zero column', Diagnostic));
    AssertFalse(Matcher.TryMatch(':9:2: empty file', Diagnostic));
    AssertFalse(Matcher.TryMatch('tool.pas:9:2: ', Diagnostic));
    AssertFalse(Matcher.TryMatch('nothing matches here', Diagnostic));
  finally
    Matcher.Free;
  end;
end;

procedure TDiagnosticTests.GenericMatcherProjectionGroupsLikeFpc;
var
  All: TCompilerDiagnosticSeverities;
  First: TCompilerDiagnostic;
  Matcher: TGenericProblemMatcher;
  Projection: TTyProblemsProjection;
  Second: TCompilerDiagnostic;
begin
  All := [cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal];
  Matcher := TGenericProblemMatcher.Create('([^:]+):(\d+):(\d+):\s+(.*)');
  Projection := TTyProblemsProjection.Create;
  try
    AssertTrue(Matcher.IsValid);
    AssertTrue(TCompilerDiagnosticParser.TryParse(
      'hello.lpr(3,2) Error: FPC failure', First));
    AssertTrue(Matcher.TryMatch('tool.pas:9:2: custom failure', Second));
    Projection.Add(First, 4);
    Projection.Add(Second, 9);
    AssertEquals(2, Projection.GroupCount(All));
    AssertEquals('hello.lpr (1)', Projection.GroupHeaderText(0, All));
    AssertEquals('tool.pas (1)', Projection.GroupHeaderText(1, All));
    AssertEquals(2, Projection.FilteredCount([cdsError]));
    AssertEquals(1, Projection.BatchIdentityAt(0));
    AssertEquals(2, Projection.BatchIdentityAt(1));
  finally
    Projection.Free;
    Matcher.Free;
  end;
end;

procedure TDiagnosticTests.MultilineFourGroupsJoinContinuationsWithError;
var
  Completed: TCompilerDiagnostic;
  Matcher: TBoundedMultilineMatcher;
begin
  Matcher := TBoundedMultilineMatcher.Create(
    '([^:]+):(\d+):(\d+):\s+(.*)', 8);
  try
    AssertTrue(Matcher.IsValid);
    AssertTrue(Matcher.FeedLine('tool.pas:9:2: build failed'));
    AssertTrue(Matcher.IsPending);
    AssertEquals(1, Matcher.PendingLines);
    AssertTrue(Matcher.FeedLine('first cause'));
    AssertTrue(Matcher.FeedLine('second cause'));
    AssertFalse(Matcher.TryTakeCompleted(Completed));
    AssertTrue(Matcher.FeedLine(''));
    AssertTrue(Matcher.TryTakeCompleted(Completed));
    AssertEquals('tool.pas', Completed.FileName);
    AssertEquals(9, Completed.Line);
    AssertEquals(2, Completed.Column);
    AssertEquals(Ord(cdsError), Ord(Completed.Severity));
    AssertEquals('build failed first cause second cause',
      Completed.MessageText);
    AssertEquals('Multiline', Completed.Producer);
    AssertEquals('tool.pas:9:2: build failed', Completed.RawLine);
    AssertEquals('', Completed.Code);
    AssertEquals(9, Completed.EndLine);
    AssertEquals(2, Completed.EndColumn);
    AssertFalse(Matcher.IsPending);
    AssertFalse(Matcher.TryTakeCompleted(Completed));
  finally
    Matcher.Free;
  end;
end;

procedure TDiagnosticTests.MultilineShortFormDefaultsColumnOne;
var
  Completed: TCompilerDiagnostic;
  Matcher: TBoundedMultilineMatcher;
begin
  Matcher := TBoundedMultilineMatcher.Create(
    '(\S+)\((\d+)\):\s+(.*)', 4);
  try
    AssertTrue(Matcher.IsValid);
    AssertTrue(Matcher.FeedLine('other.pas(4): short start'));
    AssertTrue(Matcher.FeedLine('detail'));
    AssertTrue(Matcher.FeedLine(''));
    AssertTrue(Matcher.TryTakeCompleted(Completed));
    AssertEquals('other.pas', Completed.FileName);
    AssertEquals(4, Completed.Line);
    AssertEquals(1, Completed.Column);
    AssertEquals(Ord(cdsError), Ord(Completed.Severity));
    AssertEquals('short start detail', Completed.MessageText);
    AssertEquals('Multiline', Completed.Producer);
    AssertEquals('other.pas(4): short start', Completed.RawLine);
  finally
    Matcher.Free;
  end;
end;

procedure TDiagnosticTests.MultilineBoundCompletesAtMaxLinesWithFreshStart;
var
  First, Second: TCompilerDiagnostic;
  Matcher: TBoundedMultilineMatcher;
begin
  Matcher := TBoundedMultilineMatcher.Create(
    '([^:]+):(\d+):(\d+):\s+(.*)', 2);
  try
    AssertTrue(Matcher.IsValid);
    AssertTrue(Matcher.FeedLine('tool.pas:9:2: build failed'));
    AssertTrue(Matcher.FeedLine('one'));
    AssertFalse(Matcher.IsPending);
    AssertEquals(0, Matcher.PendingLines);
    AssertTrue(Matcher.TryTakeCompleted(First));
    AssertEquals('build failed one', First.MessageText);
    AssertFalse(Matcher.IsPending);
    AssertTrue(Matcher.FeedLine('tool.pas:9:2: second run'));
    AssertTrue(Matcher.FeedLine(''));
    AssertTrue(Matcher.TryTakeCompleted(Second));
    AssertEquals('second run', Second.MessageText);
  finally
    Matcher.Free;
  end;
end;

procedure TDiagnosticTests.MultilineStaleCompletesByAgeWhileHugeAgePends;
var
  Completed: TCompilerDiagnostic;
  Matcher: TBoundedMultilineMatcher;
begin
  Matcher := TBoundedMultilineMatcher.Create(
    '([^:]+):(\d+):(\d+):\s+(.*)', 8);
  try
    AssertTrue(Matcher.FeedLine('tool.pas:9:2: build failed'));
    AssertTrue(Matcher.FlushIfStale(0));
    AssertTrue(Matcher.TryTakeCompleted(Completed));
    AssertEquals('build failed', Completed.MessageText);
    AssertTrue(Matcher.FeedLine('tool.pas:9:2: fresh start'));
    AssertFalse(Matcher.FlushIfStale(3600000));
    AssertTrue(Matcher.IsPending);
    AssertTrue(Matcher.Flush);
    AssertTrue(Matcher.TryTakeCompleted(Completed));
    AssertEquals('fresh start', Completed.MessageText);
    AssertFalse(Matcher.Flush);
  finally
    Matcher.Free;
  end;
end;

procedure TDiagnosticTests.MultilineMalformedDegradesWithReason;
var
  Completed: TCompilerDiagnostic;
  Matcher: TBoundedMultilineMatcher;
  Parsed: TCompilerDiagnostic;
begin
  Matcher := TBoundedMultilineMatcher.Create('([{)', 8);
  try
    AssertFalse(Matcher.IsValid);
    AssertTrue(Matcher.ErrorReason <> '');
    AssertFalse(Matcher.FeedLine('tool.pas:9:2: build failed'));
    AssertFalse(Matcher.TryTakeCompleted(Completed));
  finally
    Matcher.Free;
  end;
  Matcher := TBoundedMultilineMatcher.Create(
    '([^:]+):(\d+):(\d+):\s+(.*)', 0);
  try
    AssertFalse(Matcher.IsValid);
    AssertTrue(Matcher.ErrorReason <> '');
    AssertFalse(Matcher.FeedLine('tool.pas:9:2: build failed'));
    AssertFalse(Matcher.TryTakeCompleted(Completed));
  finally
    Matcher.Free;
  end;
  AssertTrue(TCompilerDiagnosticParser.TryParse(
    'hello.lpr(3,2) Error: FPC failure', Parsed));
end;

procedure TDiagnosticTests.MultilineRejectsBadStartLocations;
var
  Completed: TCompilerDiagnostic;
  Matcher: TBoundedMultilineMatcher;
begin
  Matcher := TBoundedMultilineMatcher.Create(
    '([^:]+):(\d+):(\d+):\s+(.*)', 8);
  try
    AssertTrue(Matcher.IsValid);
    AssertFalse(Matcher.FeedLine('tool.pas:0:2: zero line'));
    AssertFalse(Matcher.FeedLine(':9:2: empty file'));
    AssertFalse(Matcher.FeedLine('tool.pas:9:2: '));
    AssertFalse(Matcher.FeedLine('nothing matches here'));
    AssertFalse(Matcher.IsPending);
    AssertFalse(Matcher.TryTakeCompleted(Completed));
  finally
    Matcher.Free;
  end;
end;

initialization
  RegisterTest(TDiagnosticTests);
end.
