unit tyfpcode.ui.problems;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.build.diagnostics;

type
  TCompilerDiagnosticSeverities = set of TCompilerDiagnosticSeverity;

  TTyRelatedLocation = record
    FileName: string;
    Line: Integer;
    Column: Integer;
    EndLine: Integer;
    EndColumn: Integer;
    MessageText: string;
  end;

  TTyProblemEntry = record
    Diagnostic: TCompilerDiagnostic;
    OutputRow: Integer;
    BatchIdentity: Integer;
    StableIdentity: string;
    BuildProducer: string;
    BuildLifetime: string;
    BuildProjectPath: string;
    BuildConfiguration: string;
    BuildTargetCpu: string;
    BuildTargetOs: string;
    BuildWidgetSet: string;
    BuildSubTarget: string;
    BuildToolchainFingerprint: string;
    BuildProfileName: string;
    OwningOperation: string;
    LiveSession: string;
    RelatedLocations: array of TTyRelatedLocation;
    Tags: array of string;
    Fixes: array of string;
  end;

  TTyProblemsScope = (psAll, psProject, psFullContext, psProducer,
    psLifecycle);

  TTyProblemsQuery = record
    Scope: TTyProblemsScope;
    Severities: TCompilerDiagnosticSeverities;
    ProjectUnits: TStrings;
    ProjectPath, ConfigurationName, TargetCpu, TargetOs, WidgetSet,
      SubTarget, ToolchainFingerprint, ProfileName, Producer,
      Lifetime: string;
  end;

  TTyProblemsGroupEntry = record
    Diagnostic: TCompilerDiagnostic;
    OutputRow: Integer;
    Text: string;
  end;

  TTyProblemsGroup = record
    FileName: string;
    HeaderText: string;
    Collapsed: Boolean;
    Entries: array of TTyProblemsGroupEntry;
  end;

  TTyProblemsGroups = array of TTyProblemsGroup;

  TTyProblemsProjection = class
  private
    FEntries: array of TTyProblemEntry;
    FCollapsed: array of string;
    FNextBatchIdentity: Integer;
    FTargetPrefix: string;
    FLocalPrefix: string;
    function CollapsedIndex(const AFileName: string): Integer;
    function IsCollapsedFile(const AFileName: string): Boolean;
    function CollapsedSuffix(const AFileName: string): string;
    function SlotForIdentity(const AOutputRow: Integer;
      const ADiagnostic: TCompilerDiagnostic): Integer;
    function SlotRelatedCount(ASlot: Integer): Integer;
    function TrySlotRelated(ASlot, ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function SlotHasTag(ASlot: Integer; const ATag: string): Boolean;
    function SlotHasFix(ASlot: Integer; const AFix: string): Boolean;
    function StableHash(const ADiagnostic: TCompilerDiagnostic): string;
    function InProjectScope(const AFileName: string;
      AProjectUnits: TStrings): Boolean;
    function InBuildContext(const AEntry: TTyProblemEntry;
      const AProjectPath, AConfigurationName: string): Boolean;
    function InFullContext(const AEntry: TTyProblemEntry;
      const AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint,
      AProfileName: string): Boolean;
    function InProducer(const AEntry: TTyProblemEntry;
      const AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer: string): Boolean;
    function InLifecycle(const AEntry: TTyProblemEntry;
      const AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, ALifetime: string): Boolean;
    procedure CollectGroupFiles(
      const ASeverities: TCompilerDiagnosticSeverities; AFiles: TStrings);
    procedure CollectGroupFilesInProject(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; AFiles: TStrings);
    procedure CollectGroupFilesInBuildContext(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; AFiles: TStrings);
    procedure CollectGroupFilesInFullContext(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string; AFiles: TStrings);
    procedure CollectGroupFilesInProducer(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      AFiles: TStrings);
    procedure CollectGroupFilesInLifecycle(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer, ALifetime: string;
      AFiles: TStrings);
    function EntryText(const AEntry: TTyProblemEntry): string;
    function SeverityName(
      ASeverity: TCompilerDiagnosticSeverity): string;
  public
    constructor Create;
    procedure Clear;
    function RetireOperation(const AOperationId: string): Integer;
    function RetireOwnerGeneration(const ARoot: string;
      AGeneration: Integer): Integer;
    procedure SetTargetMapping(const ATargetPrefix,
      ALocalPrefix: string);
    procedure ClearTargetMapping;
    function MapTargetPath(const APath: string): string;
    function RestageOperation(const AOperationId: string;
      const ALines: array of string; const AOutputRows: array of Integer;
      const AProducer, ALifetime, ABuildProjectPath, ABuildConfiguration,
      ABuildTargetCpu, ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
      ABuildToolchainFingerprint, ABuildProfileName: string): Integer;
    procedure SetGroupCollapsed(const AFileName: string;
      ACollapsed: Boolean);
    function IsGroupCollapsed(const AFileName: string): Boolean;
    function Grouped(const AQuery: TTyProblemsQuery): TTyProblemsGroups;
    function ToggleGroupCollapsed(const AFileName: string): Boolean;
    function ToggleMemoHeader(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities): Boolean;
    function TryMemoBatchIdentity(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out ABatchIdentity: Integer): Boolean;
    function TryMemoStableIdentity(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out AStableIdentity: string): Boolean;
    function TryMemoCode(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out ACode: string): Boolean;
    function CodeAt(AIndex: Integer): string;
    function TryMemoOperation(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out AOperation: string): Boolean;
    function OperationAt(AIndex: Integer): string;
    function TryMemoLiveSession(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out ALiveSession: string): Boolean;
    function LiveSessionAt(AIndex: Integer): string;
    function EndLineAt(AIndex: Integer): Integer;
    function EndColumnAt(AIndex: Integer): Integer;
    function TryMemoRangeEnd(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out AEndLine, AEndColumn: Integer): Boolean;
    function RelatedLocationCountAt(AIndex: Integer): Integer;
    function TryRelatedLocationAt(AIndex, ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function TryMemoRelatedCount(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out ARelatedCount: Integer): Boolean;
    function TryMemoRelatedLocation(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function TagCountAt(AIndex: Integer): Integer;
    function HasTagAt(AIndex: Integer; const ATag: string): Boolean;
    function FixCountAt(AIndex: Integer): Integer;
    function HasFixAt(AIndex: Integer; const AFix: string): Boolean;
    function TryMemoFixCount(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out AFixCount: Integer): Boolean;
    function TryMemoHasFix(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      const AFix: string; out AHasFix: Boolean): Boolean;
    function TryMemoTagCount(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out ATagCount: Integer): Boolean;
    function TryMemoHasTag(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      const ATag: string; out AHasTag: Boolean): Boolean;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer);
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProjectPath,
      ABuildConfiguration: string); overload;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProjectPath, ABuildConfiguration,
      ABuildTargetCpu, ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
      ABuildToolchainFingerprint, ABuildProfileName: string); overload;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProducer, ABuildProjectPath,
      ABuildConfiguration, ABuildTargetCpu, ABuildTargetOs,
      ABuildWidgetSet, ABuildSubTarget, ABuildToolchainFingerprint,
      ABuildProfileName: string); overload;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProducer, ABuildLifetime,
      ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
      ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
      ABuildToolchainFingerprint, ABuildProfileName: string); overload;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProducer, ABuildLifetime,
      ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
      ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
      ABuildToolchainFingerprint, ABuildProfileName,
      AOperationId: string); overload;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProducer, ABuildLifetime,
      ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
      ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
      ABuildToolchainFingerprint, ABuildProfileName,
      AOperationId: string;
      const ARelatedLocations: array of TTyRelatedLocation); overload;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProducer, ABuildLifetime,
      ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
      ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
      ABuildToolchainFingerprint, ABuildProfileName,
      AOperationId: string;
      const ARelatedLocations: array of TTyRelatedLocation;
      const ATags: array of string); overload;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProducer, ABuildLifetime,
      ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
      ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
      ABuildToolchainFingerprint, ABuildProfileName,
      AOperationId: string;
      const ARelatedLocations: array of TTyRelatedLocation;
      const ATags: array of string;
      const AFixes: array of string); overload;
    procedure Add(const ADiagnostic: TCompilerDiagnostic;
      AOutputRow: Integer; const ABuildProducer, ABuildLifetime,
      ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
      ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
      ABuildToolchainFingerprint, ABuildProfileName,
      AOperationId: string;
      const ARelatedLocations: array of TTyRelatedLocation;
      const ATags: array of string;
      const AFixes: array of string;
      const ALiveSession: string); overload;
    function Count: Integer;
    function FilteredCount(
      const ASeverities: TCompilerDiagnosticSeverities): Integer;
    function DiagnosticAt(AIndex: Integer): TCompilerDiagnostic;
    function OutputRowAt(AIndex: Integer): Integer;
    function BatchIdentityAt(AIndex: Integer): Integer;
    function StableIdentityAt(AIndex: Integer): string;
    function RowText(AIndex: Integer): string;
    function FilteredRowText(AFilteredIndex: Integer;
      const ASeverities: TCompilerDiagnosticSeverities): string;
    function TryFilteredAt(AFilteredIndex: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function GroupCount(
      const ASeverities: TCompilerDiagnosticSeverities): Integer;
    function GroupFileName(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities): string;
    function GroupEntryCount(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities): Integer;
    function GroupedEntry(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function GroupedRowText(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities): string;
    function GroupHeaderText(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities): string;
    function TryMemoLine(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function GroupCountInProject(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings): Integer;
    function GroupFileNameInProject(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings): string;
    function GroupEntryCountInProject(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings): Integer;
    function GroupedEntryInProject(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings;
      out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function GroupedRowTextInProject(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings): string;
    function GroupHeaderTextInProject(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings): string;
    function TryMemoLineInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings;
      out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function ToggleMemoHeaderInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings): Boolean;
    function TryMemoBatchIdentityInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out ABatchIdentity: Integer): Boolean;
    function TryMemoStableIdentityInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out AStableIdentity: string): Boolean;
    function TryMemoCodeInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out ACode: string): Boolean;
    function TryMemoOperationInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out AOperation: string): Boolean;
    function TryMemoLiveSessionInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out ALiveSession: string): Boolean;
    function TryMemoRangeEndInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out AEndLine, AEndColumn: Integer): Boolean;
    function TryMemoRelatedCountInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out ARelatedCount: Integer): Boolean;
    function TryMemoRelatedLocationInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function TryMemoTagCountInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out ATagCount: Integer): Boolean;
    function TryMemoHasTagInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const ATag: string;
      out AHasTag: Boolean): Boolean;
    function TryMemoFixCountInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out AFixCount: Integer): Boolean;
    function TryMemoHasFixInProject(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AFix: string;
      out AHasFix: Boolean): Boolean;
    procedure ProblemTotals(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; out AErrors, AWarnings: Integer);
    function GroupCountInBuildContext(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string): Integer;
    function GroupFileNameInBuildContext(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string): string;
    function GroupEntryCountInBuildContext(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string): Integer;
    function GroupedEntryInBuildContext(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string;
      out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function GroupedRowTextInBuildContext(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string): string;
    function GroupHeaderTextInBuildContext(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string): string;
    function TryMemoLineInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string;
      out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function ToggleMemoHeaderInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string): Boolean;
    function TryMemoBatchIdentityInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out ABatchIdentity: Integer): Boolean;
    function TryMemoStableIdentityInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out AStableIdentity: string): Boolean;
    function TryMemoCodeInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out ACode: string): Boolean;
    function TryMemoOperationInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out AOperation: string): Boolean;
    function TryMemoLiveSessionInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out ALiveSession: string): Boolean;
    function TryMemoRangeEndInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out AEndLine, AEndColumn: Integer): Boolean;
    function TryMemoRelatedCountInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out ARelatedCount: Integer): Boolean;
    function TryMemoRelatedLocationInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function TryMemoTagCountInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out ATagCount: Integer): Boolean;
    function TryMemoHasTagInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; const ATag: string;
      out AHasTag: Boolean): Boolean;
    function TryMemoFixCountInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out AFixCount: Integer): Boolean;
    function TryMemoHasFixInBuildContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; const AFix: string;
      out AHasFix: Boolean): Boolean;
    procedure ProblemTotalsInBuildContext(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath,
      AConfigurationName: string; out AErrors, AWarnings: Integer);
    function GroupCountInFullContext(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string): Integer;
    function GroupFileNameInFullContext(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string): string;
    function GroupEntryCountInFullContext(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string): Integer;
    function GroupedEntryInFullContext(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function GroupedRowTextInFullContext(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string): string;
    function GroupHeaderTextInFullContext(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string): string;
    function TryMemoLineInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function ToggleMemoHeaderInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string): Boolean;
    function TryMemoBatchIdentityInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out ABatchIdentity: Integer): Boolean;
    function TryMemoStableIdentityInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out AStableIdentity: string): Boolean;
    function TryMemoCodeInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out ACode: string): Boolean;
    function TryMemoOperationInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out AOperation: string): Boolean;
    function TryMemoLiveSessionInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out ALiveSession: string): Boolean;
    function TryMemoRangeEndInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out AEndLine, AEndColumn: Integer): Boolean;
    function TryMemoRelatedCountInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out ARelatedCount: Integer): Boolean;
    function TryMemoRelatedLocationInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string; ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function TryMemoTagCountInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out ATagCount: Integer): Boolean;
    function TryMemoHasTagInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string; const ATag: string;
      out AHasTag: Boolean): Boolean;
    function TryMemoFixCountInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out AFixCount: Integer): Boolean;
    function TryMemoHasFixInFullContext(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string; const AFix: string;
      out AHasFix: Boolean): Boolean;
    procedure ProblemTotalsInFullContext(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName: string;
      out AErrors, AWarnings: Integer);
    function GroupCountInProducer(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string): Integer;
    function GroupFileNameInProducer(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string): string;
    function GroupEntryCountInProducer(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string): Integer;
    function GroupedEntryInProducer(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function GroupedRowTextInProducer(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string): string;
    function GroupHeaderTextInProducer(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string): string;
    function TryMemoLineInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function ToggleMemoHeaderInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string): Boolean;
    function TryMemoBatchIdentityInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out ABatchIdentity: Integer): Boolean;
    function TryMemoStableIdentityInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out AStableIdentity: string): Boolean;
    function TryMemoCodeInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out ACode: string): Boolean;
    function TryMemoOperationInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out AOperation: string): Boolean;
    function TryMemoLiveSessionInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out ALiveSession: string): Boolean;
    function TryMemoRangeEndInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out AEndLine, AEndColumn: Integer): Boolean;
    function TryMemoRelatedCountInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out ARelatedCount: Integer): Boolean;
    function TryMemoRelatedLocationInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function TryMemoTagCountInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out ATagCount: Integer): Boolean;
    function TryMemoHasTagInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      const ATag: string; out AHasTag: Boolean): Boolean;
    function TryMemoFixCountInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out AFixCount: Integer): Boolean;
    function TryMemoHasFixInProducer(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      const AFix: string; out AHasFix: Boolean): Boolean;
    procedure ProblemTotalsInProducer(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer: string;
      out AErrors, AWarnings: Integer);
    function GroupCountInLifecycle(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string): Integer;
    function GroupFileNameInLifecycle(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string): string;
    function GroupEntryCountInLifecycle(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string): Integer;
    function GroupedEntryInLifecycle(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string;
      out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function GroupedRowTextInLifecycle(AGroup, AEntry: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string): string;
    function GroupHeaderTextInLifecycle(AGroup: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string): string;
    function TryMemoLineInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string;
      out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
      out AOutputRow: Integer): Boolean;
    function ToggleMemoHeaderInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string): Boolean;
    function TryMemoBatchIdentityInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out ABatchIdentity: Integer): Boolean;
    function TryMemoStableIdentityInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out AStableIdentity: string): Boolean;
    function TryMemoCodeInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out ACode: string): Boolean;
    function TryMemoOperationInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out AOperation: string): Boolean;
    function TryMemoLiveSessionInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out ALiveSession: string): Boolean;
    function TryMemoRangeEndInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out AEndLine, AEndColumn: Integer): Boolean;
    function TryMemoRelatedCountInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out ARelatedCount: Integer): Boolean;
    function TryMemoRelatedLocationInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; ARelatedIndex: Integer;
      out ARelated: TTyRelatedLocation): Boolean;
    function TryMemoTagCountInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out ATagCount: Integer): Boolean;
    function TryMemoHasTagInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; const ATag: string;
      out AHasTag: Boolean): Boolean;
    function TryMemoFixCountInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; out AFixCount: Integer): Boolean;
    function TryMemoHasFixInLifecycle(AMemoLine: Integer;
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string; const AFix: string;
      out AHasFix: Boolean): Boolean;
    procedure ProblemTotalsInLifecycle(
      const ASeverities: TCompilerDiagnosticSeverities;
      AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer,
      ALifetime: string;
      out AErrors, AWarnings: Integer);
  end;

implementation

function TTyProblemsProjection.EntryText(
  const AEntry: TTyProblemEntry): string;
begin
  Result := '[' + SeverityName(AEntry.Diagnostic.Severity) + '] ' +
    AEntry.Diagnostic.FileName + '(' +
    IntToStr(AEntry.Diagnostic.Line) + ',' +
    IntToStr(AEntry.Diagnostic.Column) + '): ' +
    AEntry.Diagnostic.MessageText;
end;

function TTyProblemsProjection.SeverityName(
  ASeverity: TCompilerDiagnosticSeverity): string;
begin
  case ASeverity of
    cdsHint: Result := 'Hint';
    cdsNote: Result := 'Note';
    cdsWarning: Result := 'Warning';
    cdsError: Result := 'Error';
    cdsFatal: Result := 'Fatal';
  end;
end;

procedure TTyProblemsProjection.Clear;
begin
  SetLength(FEntries, 0);
  SetLength(FCollapsed, 0);
  FNextBatchIdentity := 1;
  FTargetPrefix := '';
  FLocalPrefix := '';
end;

function TTyProblemsProjection.RetireOperation(
  const AOperationId: string): Integer;
var
  FileIndex: Integer;
  HasEntry: Boolean;
  Kept: Integer;
  ReadIndex: Integer;
  Scan: Integer;
begin
  Result := 0;
  if AOperationId = '' then
    Exit;
  Kept := 0;
  for ReadIndex := 0 to High(FEntries) do
    if FEntries[ReadIndex].OwningOperation <> AOperationId then
    begin
      if Kept <> ReadIndex then
        FEntries[Kept] := FEntries[ReadIndex];
      Inc(Kept);
    end;
  Result := Length(FEntries) - Kept;
  if Result = 0 then
    Exit;
  SetLength(FEntries, Kept);
  for FileIndex := High(FCollapsed) downto 0 do
  begin
    HasEntry := False;
    for Scan := 0 to High(FEntries) do
      if FEntries[Scan].Diagnostic.FileName = FCollapsed[FileIndex] then
      begin
        HasEntry := True;
        Break;
      end;
    if not HasEntry then
    begin
      for Scan := FileIndex to High(FCollapsed) - 1 do
        FCollapsed[Scan] := FCollapsed[Scan + 1];
      SetLength(FCollapsed, Length(FCollapsed) - 1);
    end;
  end;
end;

function TTyProblemsProjection.RetireOwnerGeneration(
  const ARoot: string; AGeneration: Integer): Integer;
var
  CharIndex: Integer;
  DashPos: Integer;
  FileIndex: Integer;
  HasEntry: Boolean;
  Kept: Integer;
  Matched: Boolean;
  OwnerText: string;
  ReadIndex: Integer;
  Scan: Integer;
  Tail: string;
  TailValue: Integer;
begin
  Result := 0;
  if ARoot = '' then
    Exit;
  if AGeneration <= 0 then
    Exit;
  Kept := 0;
  for ReadIndex := 0 to High(FEntries) do
  begin
    Matched := False;
    OwnerText := FEntries[ReadIndex].OwningOperation;
    DashPos := LastDelimiter('-', OwnerText);
    if (DashPos > 1) and (DashPos < Length(OwnerText)) then
      if Copy(OwnerText, 1, DashPos - 1) = ARoot then
      begin
        Tail := Copy(OwnerText, DashPos + 1,
          Length(OwnerText) - DashPos);
        Matched := Length(Tail) > 0;
        for CharIndex := 1 to Length(Tail) do
          if not (Tail[CharIndex] in ['0'..'9']) then
          begin
            Matched := False;
            Break;
          end;
        if Matched then
          Matched := TryStrToInt(Tail, TailValue) and
            (TailValue = AGeneration);
      end;
    if not Matched then
    begin
      if Kept <> ReadIndex then
        FEntries[Kept] := FEntries[ReadIndex];
      Inc(Kept);
    end;
  end;
  Result := Length(FEntries) - Kept;
  if Result = 0 then
    Exit;
  SetLength(FEntries, Kept);
  for FileIndex := High(FCollapsed) downto 0 do
  begin
    HasEntry := False;
    for Scan := 0 to High(FEntries) do
      if FEntries[Scan].Diagnostic.FileName = FCollapsed[FileIndex] then
      begin
        HasEntry := True;
        Break;
      end;
    if not HasEntry then
    begin
      for Scan := FileIndex to High(FCollapsed) - 1 do
        FCollapsed[Scan] := FCollapsed[Scan + 1];
      SetLength(FCollapsed, Length(FCollapsed) - 1);
    end;
  end;
end;

function TTyProblemsProjection.RestageOperation(
  const AOperationId: string;
  const ALines: array of string; const AOutputRows: array of Integer;
  const AProducer, ALifetime, ABuildProjectPath, ABuildConfiguration,
  ABuildTargetCpu, ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
  ABuildToolchainFingerprint, ABuildProfileName: string): Integer;
var
  Diagnostic: TCompilerDiagnostic;
  LineIndex: Integer;
begin
  Result := 0;
  if AOperationId = '' then
    Exit;
  Result := RetireOperation(AOperationId);
  for LineIndex := 0 to High(ALines) do
  begin
    if not TCompilerDiagnosticParser.TryParse(ALines[LineIndex],
      Diagnostic) then
      Continue;
    if LineIndex <= High(AOutputRows) then
      Add(Diagnostic, AOutputRows[LineIndex], AProducer, ALifetime,
        ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
        ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
        ABuildToolchainFingerprint, ABuildProfileName, AOperationId)
    else
      Add(Diagnostic, 0, AProducer, ALifetime,
        ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
        ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
        ABuildToolchainFingerprint, ABuildProfileName, AOperationId);
  end;
end;

procedure TTyProblemsProjection.SetTargetMapping(const ATargetPrefix,
  ALocalPrefix: string);
begin
  FTargetPrefix := ATargetPrefix;
  FLocalPrefix := ALocalPrefix;
end;

procedure TTyProblemsProjection.ClearTargetMapping;
begin
  FTargetPrefix := '';
  FLocalPrefix := '';
end;

function TTyProblemsProjection.MapTargetPath(const APath: string): string;
begin
  Result := APath;
  if FTargetPrefix = '' then
    Exit;
  if FLocalPrefix = '' then
    Exit;
  if Copy(APath, 1, Length(FTargetPrefix)) <> FTargetPrefix then
    Exit;
  Result := FLocalPrefix + Copy(APath, Length(FTargetPrefix) + 1, MaxInt);
end;

constructor TTyProblemsProjection.Create;
begin
  inherited Create;
  FNextBatchIdentity := 1;
  FTargetPrefix := '';
  FLocalPrefix := '';
end;

function TTyProblemsProjection.SlotForIdentity(
  const AOutputRow: Integer;
  const ADiagnostic: TCompilerDiagnostic): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FEntries) do
    if (FEntries[I].OutputRow = AOutputRow) and
      (FEntries[I].Diagnostic.FileName = ADiagnostic.FileName) and
      (FEntries[I].Diagnostic.Line = ADiagnostic.Line) and
      (FEntries[I].Diagnostic.Column = ADiagnostic.Column) and
      (FEntries[I].Diagnostic.Severity = ADiagnostic.Severity) and
      (FEntries[I].Diagnostic.MessageText = ADiagnostic.MessageText) and
      (FEntries[I].Diagnostic.Producer = ADiagnostic.Producer) then
      Exit(I);
  Result := -1;
end;

{$PUSH}{$Q-}{$R-}
function TTyProblemsProjection.StableHash(
  const ADiagnostic: TCompilerDiagnostic): string;
const
  HexDigits: array[0..15] of Char = ('0', '1', '2', '3', '4', '5', '6',
    '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F');
  OffsetBasis: Int64 = -3750763034362895579;
  Prime: Int64 = 1099511628211;
var
  Feed: Int64;
  I: Integer;
  Nibble: Integer;
  Payload: string;
begin
  Payload := ADiagnostic.FileName + #0 + IntToStr(ADiagnostic.Line) +
    #0 + IntToStr(ADiagnostic.Column) + #0 +
    IntToStr(Ord(ADiagnostic.Severity)) + #0 +
    ADiagnostic.MessageText + #0 + ADiagnostic.Producer;
  if ADiagnostic.Code <> '' then
    Payload := Payload + #0 + ADiagnostic.Code;
  Feed := OffsetBasis;
  for I := 1 to Length(Payload) do
  begin
    Feed := Feed xor (Ord(Payload[I]) and $FF);
    Feed := Feed * Prime;
  end;
  Result := '';
  for Nibble := 15 downto 0 do
    Result := Result + HexDigits[Integer((QWord(Feed) shr (Nibble * 4))
      and $F)];
end;
{$POP}

function TTyProblemsProjection.CollapsedIndex(
  const AFileName: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FCollapsed) do
    if FCollapsed[I] = AFileName then
      Exit(I);
  Result := -1;
end;

function TTyProblemsProjection.IsCollapsedFile(
  const AFileName: string): Boolean;
begin
  Result := CollapsedIndex(AFileName) >= 0;
end;

function TTyProblemsProjection.CollapsedSuffix(
  const AFileName: string): string;
begin
  if IsCollapsedFile(AFileName) then
    Result := ' [+]'
  else
    Result := '';
end;

procedure TTyProblemsProjection.SetGroupCollapsed(
  const AFileName: string; ACollapsed: Boolean);
var
  Slot: Integer;
  I: Integer;
begin
  Slot := CollapsedIndex(AFileName);
  if ACollapsed then
  begin
    if Slot >= 0 then
      Exit;
    Slot := Length(FCollapsed);
    SetLength(FCollapsed, Slot + 1);
    FCollapsed[Slot] := AFileName;
  end
  else if Slot >= 0 then
  begin
    for I := Slot to High(FCollapsed) - 1 do
      FCollapsed[I] := FCollapsed[I + 1];
    SetLength(FCollapsed, Length(FCollapsed) - 1);
  end;
end;

function TTyProblemsProjection.IsGroupCollapsed(
  const AFileName: string): Boolean;
begin
  Result := IsCollapsedFile(AFileName);
end;

function TTyProblemsProjection.Grouped(
  const AQuery: TTyProblemsQuery): TTyProblemsGroups;
var
  Counts: array of Integer;
  Files, Units: TStringList;
  Group, Index, Slot: Integer;
  Name: string;

  function InScope(const AEntry: TTyProblemEntry): Boolean;
  var
    Found: Integer;
  begin
    if Assigned(Units) and
      not Units.Find(AEntry.Diagnostic.FileName, Found) then
      Exit(False);
    with AQuery do
      case Scope of
        psFullContext:
          Result := InFullContext(AEntry, ProjectPath, ConfigurationName,
            TargetCpu, TargetOs, WidgetSet, SubTarget, ToolchainFingerprint,
            ProfileName);
        psProducer:
          Result := InProducer(AEntry, ProjectPath, ConfigurationName,
            TargetCpu, TargetOs, WidgetSet, SubTarget, ToolchainFingerprint,
            ProfileName, Producer);
        psLifecycle:
          Result := InLifecycle(AEntry, ProjectPath, ConfigurationName,
            TargetCpu, TargetOs, WidgetSet, SubTarget, ToolchainFingerprint,
            ProfileName, Producer, Lifetime);
      else
        Result := True;
      end;
  end;

begin
  Result := nil;
  Units := nil;
  Files := TStringList.Create;
  try
    Files.Sorted := True;
    if Assigned(AQuery.ProjectUnits) and (AQuery.Scope <> psAll) then
    begin
      Units := TStringList.Create;
      Units.CaseSensitive := FileNameCaseSensitive;
      Units.Sorted := True;
      Units.Duplicates := dupIgnore;
      for Index := 0 to AQuery.ProjectUnits.Count - 1 do
        if AQuery.ProjectUnits[Index] <> '' then
          Units.Add(AQuery.ProjectUnits[Index]);
    end;
    for Index := 0 to High(FEntries) do
    begin
      if not (FEntries[Index].Diagnostic.Severity in AQuery.Severities) then
        Continue;
      if not InScope(FEntries[Index]) then
        Continue;
      Name := FEntries[Index].Diagnostic.FileName;
      if Files.Find(Name, Slot) then
        Group := PtrInt(Files.Objects[Slot])
      else
      begin
        Group := Length(Result);
        SetLength(Result, Group + 1);
        SetLength(Counts, Group + 1);
        Result[Group].FileName := Name;
        Result[Group].Collapsed := IsCollapsedFile(Name);
        Counts[Group] := 0;
        Files.AddObject(Name, TObject(PtrInt(Group)));
      end;
      if Name <> Result[Group].FileName then
        Continue;
      if Counts[Group] >= Length(Result[Group].Entries) then
        SetLength(Result[Group].Entries, Counts[Group] * 2 + 4);
      Result[Group].Entries[Counts[Group]].Diagnostic :=
        FEntries[Index].Diagnostic;
      Result[Group].Entries[Counts[Group]].OutputRow :=
        FEntries[Index].OutputRow;
      Result[Group].Entries[Counts[Group]].Text := EntryText(FEntries[Index]);
      Inc(Counts[Group]);
    end;
    for Group := 0 to High(Result) do
    begin
      SetLength(Result[Group].Entries, Counts[Group]);
      Result[Group].HeaderText := Result[Group].FileName + ' (' +
        IntToStr(Counts[Group]) + ')' + CollapsedSuffix(Result[Group].FileName);
    end;
  finally
    Units.Free;
    Files.Free;
  end;
end;

function TTyProblemsProjection.ToggleGroupCollapsed(
  const AFileName: string): Boolean;
begin
  Result := not IsCollapsedFile(AFileName);
  SetGroupCollapsed(AFileName, Result);
end;

function TTyProblemsProjection.ToggleMemoHeader(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCount(ASeverities) - 1 do
  begin
    Wanted := GroupFileName(Group, ASeverities);
    if Cursor = AMemoLine then
    begin
      ToggleGroupCollapsed(Wanted);
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCount(Group, ASeverities) - 1 do
    begin
      if Cursor = AMemoLine then
        Exit;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.TryMemoBatchIdentity(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out ABatchIdentity: Integer): Boolean;
begin
  Result := TryMemoBatchIdentityInProject(AMemoLine, ASeverities, nil,
    ABatchIdentity);
end;

function TTyProblemsProjection.TryMemoStableIdentity(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out AStableIdentity: string): Boolean;
begin
  Result := TryMemoStableIdentityInProject(AMemoLine, ASeverities, nil,
    AStableIdentity);
end;

function TTyProblemsProjection.TryMemoCode(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out ACode: string): Boolean;
begin
  Result := TryMemoCodeInProject(AMemoLine, ASeverities, nil, ACode);
end;

function TTyProblemsProjection.TryMemoOperation(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out AOperation: string): Boolean;
begin
  Result := TryMemoOperationInProject(AMemoLine, ASeverities, nil,
    AOperation);
end;

function TTyProblemsProjection.TryMemoLiveSession(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out ALiveSession: string): Boolean;
begin
  Result := TryMemoLiveSessionInProject(AMemoLine, ASeverities, nil,
    ALiveSession);
end;

function TTyProblemsProjection.TryMemoRangeEnd(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out AEndLine, AEndColumn: Integer): Boolean;
begin
  Result := TryMemoRangeEndInProject(AMemoLine, ASeverities, nil,
    AEndLine, AEndColumn);
end;

procedure ClearRelated(out ARelated: TTyRelatedLocation);
begin
  ARelated.FileName := '';
  ARelated.Line := 0;
  ARelated.Column := 0;
  ARelated.EndLine := 0;
  ARelated.EndColumn := 0;
  ARelated.MessageText := '';
end;

function TTyProblemsProjection.RelatedLocationCountAt(
  AIndex: Integer): Integer;
begin
  Result := Length(FEntries[AIndex].RelatedLocations);
end;

function TTyProblemsProjection.TryRelatedLocationAt(AIndex,
  ARelatedIndex: Integer; out ARelated: TTyRelatedLocation): Boolean;
begin
  ClearRelated(ARelated);
  Result := False;
  if (AIndex < 0) or (AIndex >= Length(FEntries)) then
    Exit;
  if (ARelatedIndex < 0) or
    (ARelatedIndex >= Length(FEntries[AIndex].RelatedLocations)) then
    Exit;
  ARelated := FEntries[AIndex].RelatedLocations[ARelatedIndex];
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedCount(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out ARelatedCount: Integer): Boolean;
begin
  Result := TryMemoRelatedCountInProject(AMemoLine, ASeverities, nil,
    ARelatedCount);
end;

function TTyProblemsProjection.TryMemoRelatedLocation(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities; ARelatedIndex: Integer;
  out ARelated: TTyRelatedLocation): Boolean;
begin
  Result := TryMemoRelatedLocationInProject(AMemoLine, ASeverities, nil,
    ARelatedIndex, ARelated);
end;

function TTyProblemsProjection.SlotHasTag(ASlot: Integer;
  const ATag: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  if (ASlot < 0) or (ASlot >= Length(FEntries)) then
    Exit;
  for I := 0 to High(FEntries[ASlot].Tags) do
    if FEntries[ASlot].Tags[I] = ATag then
      Exit(True);
end;

function TTyProblemsProjection.SlotHasFix(ASlot: Integer;
  const AFix: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  if (ASlot < 0) or (ASlot >= Length(FEntries)) then
    Exit;
  for I := 0 to High(FEntries[ASlot].Fixes) do
    if FEntries[ASlot].Fixes[I] = AFix then
      Exit(True);
end;

function TTyProblemsProjection.TagCountAt(AIndex: Integer): Integer;
begin
  Result := Length(FEntries[AIndex].Tags);
end;

function TTyProblemsProjection.HasTagAt(AIndex: Integer;
  const ATag: string): Boolean;
begin
  Result := SlotHasTag(AIndex, ATag);
end;

function TTyProblemsProjection.TryMemoTagCount(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out ATagCount: Integer): Boolean;
begin
  Result := TryMemoTagCountInProject(AMemoLine, ASeverities, nil,
    ATagCount);
end;

function TTyProblemsProjection.TryMemoHasTag(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  const ATag: string; out AHasTag: Boolean): Boolean;
begin
  Result := TryMemoHasTagInProject(AMemoLine, ASeverities, nil, ATag,
    AHasTag);
end;

function TTyProblemsProjection.FixCountAt(AIndex: Integer): Integer;
begin
  Result := Length(FEntries[AIndex].Fixes);
end;

function TTyProblemsProjection.HasFixAt(AIndex: Integer;
  const AFix: string): Boolean;
begin
  Result := SlotHasFix(AIndex, AFix);
end;

function TTyProblemsProjection.TryMemoFixCount(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out AFixCount: Integer): Boolean;
begin
  Result := TryMemoFixCountInProject(AMemoLine, ASeverities, nil,
    AFixCount);
end;

function TTyProblemsProjection.TryMemoHasFix(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  const AFix: string; out AHasFix: Boolean): Boolean;
begin
  Result := TryMemoHasFixInProject(AMemoLine, ASeverities, nil, AFix,
    AHasFix);
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer);
begin
  Add(ADiagnostic, AOutputRow, '', '');
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProjectPath, ABuildConfiguration: string);
begin
  Add(ADiagnostic, AOutputRow, ABuildProjectPath, ABuildConfiguration,
    '', '', '', '', '', '');
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
  ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
  ABuildToolchainFingerprint, ABuildProfileName: string);
begin
  Add(ADiagnostic, AOutputRow, ADiagnostic.Producer, ABuildProjectPath,
    ABuildConfiguration, ABuildTargetCpu, ABuildTargetOs,
    ABuildWidgetSet, ABuildSubTarget, ABuildToolchainFingerprint,
    ABuildProfileName);
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProducer, ABuildProjectPath, ABuildConfiguration,
  ABuildTargetCpu, ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
  ABuildToolchainFingerprint, ABuildProfileName: string);
begin
  Add(ADiagnostic, AOutputRow, ABuildProducer, 'Build',
    ABuildProjectPath, ABuildConfiguration, ABuildTargetCpu,
    ABuildTargetOs, ABuildWidgetSet, ABuildSubTarget,
    ABuildToolchainFingerprint, ABuildProfileName);
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProducer, ABuildLifetime, ABuildProjectPath,
  ABuildConfiguration, ABuildTargetCpu, ABuildTargetOs,
  ABuildWidgetSet, ABuildSubTarget, ABuildToolchainFingerprint,
  ABuildProfileName: string);
var
  Mapped: TCompilerDiagnostic;
  Slot: Integer;
begin
  Mapped := ADiagnostic;
  Mapped.FileName := MapTargetPath(ADiagnostic.FileName);
  Slot := Length(FEntries);
  SetLength(FEntries, Slot + 1);
  FEntries[Slot].Diagnostic := Mapped;
  FEntries[Slot].OutputRow := AOutputRow;
  FEntries[Slot].BatchIdentity := FNextBatchIdentity;
  Inc(FNextBatchIdentity);
  FEntries[Slot].StableIdentity := StableHash(Mapped);
  FEntries[Slot].BuildProducer := ABuildProducer;
  FEntries[Slot].BuildLifetime := ABuildLifetime;
  FEntries[Slot].BuildProjectPath := ABuildProjectPath;
  FEntries[Slot].BuildConfiguration := ABuildConfiguration;
  FEntries[Slot].BuildTargetCpu := ABuildTargetCpu;
  FEntries[Slot].BuildTargetOs := ABuildTargetOs;
  FEntries[Slot].BuildWidgetSet := ABuildWidgetSet;
  FEntries[Slot].BuildSubTarget := ABuildSubTarget;
  FEntries[Slot].BuildToolchainFingerprint := ABuildToolchainFingerprint;
  FEntries[Slot].BuildProfileName := ABuildProfileName;
  FEntries[Slot].OwningOperation := '';
  FEntries[Slot].LiveSession := '';
  SetLength(FEntries[Slot].RelatedLocations, 0);
  SetLength(FEntries[Slot].Tags, 0);
  SetLength(FEntries[Slot].Fixes, 0);
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProducer, ABuildLifetime, ABuildProjectPath,
  ABuildConfiguration, ABuildTargetCpu, ABuildTargetOs,
  ABuildWidgetSet, ABuildSubTarget, ABuildToolchainFingerprint,
  ABuildProfileName, AOperationId: string);
var
  Mapped: TCompilerDiagnostic;
  Slot: Integer;
begin
  Mapped := ADiagnostic;
  Mapped.FileName := MapTargetPath(ADiagnostic.FileName);
  Slot := Length(FEntries);
  SetLength(FEntries, Slot + 1);
  FEntries[Slot].Diagnostic := Mapped;
  FEntries[Slot].OutputRow := AOutputRow;
  FEntries[Slot].BatchIdentity := FNextBatchIdentity;
  Inc(FNextBatchIdentity);
  FEntries[Slot].StableIdentity := StableHash(Mapped);
  FEntries[Slot].BuildProducer := ABuildProducer;
  FEntries[Slot].BuildLifetime := ABuildLifetime;
  FEntries[Slot].BuildProjectPath := ABuildProjectPath;
  FEntries[Slot].BuildConfiguration := ABuildConfiguration;
  FEntries[Slot].BuildTargetCpu := ABuildTargetCpu;
  FEntries[Slot].BuildTargetOs := ABuildTargetOs;
  FEntries[Slot].BuildWidgetSet := ABuildWidgetSet;
  FEntries[Slot].BuildSubTarget := ABuildSubTarget;
  FEntries[Slot].BuildToolchainFingerprint := ABuildToolchainFingerprint;
  FEntries[Slot].BuildProfileName := ABuildProfileName;
  FEntries[Slot].OwningOperation := AOperationId;
  FEntries[Slot].LiveSession := '';
  SetLength(FEntries[Slot].RelatedLocations, 0);
  SetLength(FEntries[Slot].Tags, 0);
  SetLength(FEntries[Slot].Fixes, 0);
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProducer, ABuildLifetime, ABuildProjectPath,
  ABuildConfiguration, ABuildTargetCpu, ABuildTargetOs,
  ABuildWidgetSet, ABuildSubTarget, ABuildToolchainFingerprint,
  ABuildProfileName, AOperationId: string;
  const ARelatedLocations: array of TTyRelatedLocation);
var
  I: Integer;
  Mapped: TCompilerDiagnostic;
  Slot: Integer;
begin
  Mapped := ADiagnostic;
  Mapped.FileName := MapTargetPath(ADiagnostic.FileName);
  Slot := Length(FEntries);
  SetLength(FEntries, Slot + 1);
  FEntries[Slot].Diagnostic := Mapped;
  FEntries[Slot].OutputRow := AOutputRow;
  FEntries[Slot].BatchIdentity := FNextBatchIdentity;
  Inc(FNextBatchIdentity);
  FEntries[Slot].StableIdentity := StableHash(Mapped);
  FEntries[Slot].BuildProducer := ABuildProducer;
  FEntries[Slot].BuildLifetime := ABuildLifetime;
  FEntries[Slot].BuildProjectPath := ABuildProjectPath;
  FEntries[Slot].BuildConfiguration := ABuildConfiguration;
  FEntries[Slot].BuildTargetCpu := ABuildTargetCpu;
  FEntries[Slot].BuildTargetOs := ABuildTargetOs;
  FEntries[Slot].BuildWidgetSet := ABuildWidgetSet;
  FEntries[Slot].BuildSubTarget := ABuildSubTarget;
  FEntries[Slot].BuildToolchainFingerprint := ABuildToolchainFingerprint;
  FEntries[Slot].BuildProfileName := ABuildProfileName;
  FEntries[Slot].OwningOperation := AOperationId;
  FEntries[Slot].LiveSession := '';
  SetLength(FEntries[Slot].RelatedLocations, Length(ARelatedLocations));
  for I := 0 to High(ARelatedLocations) do
  begin
    FEntries[Slot].RelatedLocations[I] := ARelatedLocations[I];
    FEntries[Slot].RelatedLocations[I].FileName :=
      MapTargetPath(ARelatedLocations[I].FileName);
  end;
  SetLength(FEntries[Slot].Tags, 0);
  SetLength(FEntries[Slot].Fixes, 0);
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProducer, ABuildLifetime, ABuildProjectPath,
  ABuildConfiguration, ABuildTargetCpu, ABuildTargetOs,
  ABuildWidgetSet, ABuildSubTarget, ABuildToolchainFingerprint,
  ABuildProfileName, AOperationId: string;
  const ARelatedLocations: array of TTyRelatedLocation;
  const ATags: array of string);
var
  I: Integer;
  Mapped: TCompilerDiagnostic;
  Slot: Integer;
begin
  Mapped := ADiagnostic;
  Mapped.FileName := MapTargetPath(ADiagnostic.FileName);
  Slot := Length(FEntries);
  SetLength(FEntries, Slot + 1);
  FEntries[Slot].Diagnostic := Mapped;
  FEntries[Slot].OutputRow := AOutputRow;
  FEntries[Slot].BatchIdentity := FNextBatchIdentity;
  Inc(FNextBatchIdentity);
  FEntries[Slot].StableIdentity := StableHash(Mapped);
  FEntries[Slot].BuildProducer := ABuildProducer;
  FEntries[Slot].BuildLifetime := ABuildLifetime;
  FEntries[Slot].BuildProjectPath := ABuildProjectPath;
  FEntries[Slot].BuildConfiguration := ABuildConfiguration;
  FEntries[Slot].BuildTargetCpu := ABuildTargetCpu;
  FEntries[Slot].BuildTargetOs := ABuildTargetOs;
  FEntries[Slot].BuildWidgetSet := ABuildWidgetSet;
  FEntries[Slot].BuildSubTarget := ABuildSubTarget;
  FEntries[Slot].BuildToolchainFingerprint := ABuildToolchainFingerprint;
  FEntries[Slot].BuildProfileName := ABuildProfileName;
  FEntries[Slot].OwningOperation := AOperationId;
  FEntries[Slot].LiveSession := '';
  SetLength(FEntries[Slot].RelatedLocations, Length(ARelatedLocations));
  for I := 0 to High(ARelatedLocations) do
  begin
    FEntries[Slot].RelatedLocations[I] := ARelatedLocations[I];
    FEntries[Slot].RelatedLocations[I].FileName :=
      MapTargetPath(ARelatedLocations[I].FileName);
  end;
  SetLength(FEntries[Slot].Tags, Length(ATags));
  for I := 0 to High(ATags) do
    FEntries[Slot].Tags[I] := ATags[I];
  SetLength(FEntries[Slot].Fixes, 0);
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProducer, ABuildLifetime, ABuildProjectPath,
  ABuildConfiguration, ABuildTargetCpu, ABuildTargetOs,
  ABuildWidgetSet, ABuildSubTarget, ABuildToolchainFingerprint,
  ABuildProfileName, AOperationId: string;
  const ARelatedLocations: array of TTyRelatedLocation;
  const ATags: array of string;
  const AFixes: array of string);
var
  I: Integer;
  Mapped: TCompilerDiagnostic;
  Slot: Integer;
begin
  Mapped := ADiagnostic;
  Mapped.FileName := MapTargetPath(ADiagnostic.FileName);
  Slot := Length(FEntries);
  SetLength(FEntries, Slot + 1);
  FEntries[Slot].Diagnostic := Mapped;
  FEntries[Slot].OutputRow := AOutputRow;
  FEntries[Slot].BatchIdentity := FNextBatchIdentity;
  Inc(FNextBatchIdentity);
  FEntries[Slot].StableIdentity := StableHash(Mapped);
  FEntries[Slot].BuildProducer := ABuildProducer;
  FEntries[Slot].BuildLifetime := ABuildLifetime;
  FEntries[Slot].BuildProjectPath := ABuildProjectPath;
  FEntries[Slot].BuildConfiguration := ABuildConfiguration;
  FEntries[Slot].BuildTargetCpu := ABuildTargetCpu;
  FEntries[Slot].BuildTargetOs := ABuildTargetOs;
  FEntries[Slot].BuildWidgetSet := ABuildWidgetSet;
  FEntries[Slot].BuildSubTarget := ABuildSubTarget;
  FEntries[Slot].BuildToolchainFingerprint := ABuildToolchainFingerprint;
  FEntries[Slot].BuildProfileName := ABuildProfileName;
  FEntries[Slot].OwningOperation := AOperationId;
  SetLength(FEntries[Slot].RelatedLocations, Length(ARelatedLocations));
  for I := 0 to High(ARelatedLocations) do
  begin
    FEntries[Slot].RelatedLocations[I] := ARelatedLocations[I];
    FEntries[Slot].RelatedLocations[I].FileName :=
      MapTargetPath(ARelatedLocations[I].FileName);
  end;
  SetLength(FEntries[Slot].Tags, Length(ATags));
  for I := 0 to High(ATags) do
    FEntries[Slot].Tags[I] := ATags[I];
  SetLength(FEntries[Slot].Fixes, Length(AFixes));
  for I := 0 to High(AFixes) do
    FEntries[Slot].Fixes[I] := AFixes[I];
  FEntries[Slot].LiveSession := '';
end;

procedure TTyProblemsProjection.Add(
  const ADiagnostic: TCompilerDiagnostic; AOutputRow: Integer;
  const ABuildProducer, ABuildLifetime, ABuildProjectPath,
  ABuildConfiguration, ABuildTargetCpu, ABuildTargetOs,
  ABuildWidgetSet, ABuildSubTarget, ABuildToolchainFingerprint,
  ABuildProfileName, AOperationId: string;
  const ARelatedLocations: array of TTyRelatedLocation;
  const ATags: array of string;
  const AFixes: array of string;
  const ALiveSession: string);
var
  I: Integer;
  MappedDiagnostic: TCompilerDiagnostic;
  Slot: Integer;
begin
  MappedDiagnostic := ADiagnostic;
  MappedDiagnostic.FileName := MapTargetPath(ADiagnostic.FileName);
  Slot := Length(FEntries);
  SetLength(FEntries, Slot + 1);
  FEntries[Slot].Diagnostic := MappedDiagnostic;
  FEntries[Slot].OutputRow := AOutputRow;
  FEntries[Slot].BatchIdentity := FNextBatchIdentity;
  Inc(FNextBatchIdentity);
  FEntries[Slot].StableIdentity := StableHash(MappedDiagnostic);
  FEntries[Slot].BuildProducer := ABuildProducer;
  FEntries[Slot].BuildLifetime := ABuildLifetime;
  FEntries[Slot].BuildProjectPath := ABuildProjectPath;
  FEntries[Slot].BuildConfiguration := ABuildConfiguration;
  FEntries[Slot].BuildTargetCpu := ABuildTargetCpu;
  FEntries[Slot].BuildTargetOs := ABuildTargetOs;
  FEntries[Slot].BuildWidgetSet := ABuildWidgetSet;
  FEntries[Slot].BuildSubTarget := ABuildSubTarget;
  FEntries[Slot].BuildToolchainFingerprint := ABuildToolchainFingerprint;
  FEntries[Slot].BuildProfileName := ABuildProfileName;
  FEntries[Slot].OwningOperation := AOperationId;
  FEntries[Slot].LiveSession := ALiveSession;
  SetLength(FEntries[Slot].RelatedLocations, Length(ARelatedLocations));
  for I := 0 to High(ARelatedLocations) do
  begin
    FEntries[Slot].RelatedLocations[I] := ARelatedLocations[I];
    FEntries[Slot].RelatedLocations[I].FileName :=
      MapTargetPath(ARelatedLocations[I].FileName);
  end;
  SetLength(FEntries[Slot].Tags, Length(ATags));
  for I := 0 to High(ATags) do
    FEntries[Slot].Tags[I] := ATags[I];
  SetLength(FEntries[Slot].Fixes, Length(AFixes));
  for I := 0 to High(AFixes) do
    FEntries[Slot].Fixes[I] := AFixes[I];
end;

function TTyProblemsProjection.Count: Integer;
begin
  Result := Length(FEntries);
end;

function TTyProblemsProjection.FilteredCount(
  const ASeverities: TCompilerDiagnosticSeverities): Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FEntries) do
    if FEntries[I].Diagnostic.Severity in ASeverities then
      Inc(Result);
end;

function TTyProblemsProjection.DiagnosticAt(
  AIndex: Integer): TCompilerDiagnostic;
begin
  Result := FEntries[AIndex].Diagnostic;
end;

function TTyProblemsProjection.OutputRowAt(AIndex: Integer): Integer;
begin
  Result := FEntries[AIndex].OutputRow;
end;

function TTyProblemsProjection.BatchIdentityAt(AIndex: Integer): Integer;
begin
  Result := FEntries[AIndex].BatchIdentity;
end;

function TTyProblemsProjection.StableIdentityAt(AIndex: Integer): string;
begin
  Result := FEntries[AIndex].StableIdentity;
end;

function TTyProblemsProjection.CodeAt(AIndex: Integer): string;
begin
  Result := FEntries[AIndex].Diagnostic.Code;
end;

function TTyProblemsProjection.OperationAt(AIndex: Integer): string;
begin
  Result := FEntries[AIndex].OwningOperation;
end;

function TTyProblemsProjection.LiveSessionAt(AIndex: Integer): string;
begin
  Result := FEntries[AIndex].LiveSession;
end;

function TTyProblemsProjection.EndLineAt(AIndex: Integer): Integer;
begin
  Result := FEntries[AIndex].Diagnostic.EndLine;
end;

function TTyProblemsProjection.EndColumnAt(AIndex: Integer): Integer;
begin
  Result := FEntries[AIndex].Diagnostic.EndColumn;
end;

function TTyProblemsProjection.RowText(AIndex: Integer): string;
begin
  Result := EntryText(FEntries[AIndex]);
end;

function TTyProblemsProjection.FilteredRowText(AFilteredIndex: Integer;
  const ASeverities: TCompilerDiagnosticSeverities): string;
var
  Diagnostic: TCompilerDiagnostic;
  Entry: TTyProblemEntry;
  OutputRow: Integer;
begin
  Result := '';
  if not TryFilteredAt(AFilteredIndex, ASeverities, Diagnostic,
    OutputRow) then
    Exit;
  Entry.Diagnostic := Diagnostic;
  Entry.OutputRow := OutputRow;
  Result := EntryText(Entry);
end;

function TTyProblemsProjection.TryFilteredAt(AFilteredIndex: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  I: Integer;
  Seen: Integer;
begin
  Result := False;
  Seen := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if Seen = AFilteredIndex then
    begin
      ADiagnostic := FEntries[I].Diagnostic;
      AOutputRow := FEntries[I].OutputRow;
      Result := True;
      Exit;
    end;
    Inc(Seen);
  end;
end;

procedure TTyProblemsProjection.CollectGroupFiles(
  const ASeverities: TCompilerDiagnosticSeverities; AFiles: TStrings);
begin
  CollectGroupFilesInProject(ASeverities, nil, AFiles);
end;

procedure TTyProblemsProjection.CollectGroupFilesInProject(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; AFiles: TStrings);
var
  I: Integer;
begin
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      (AFiles.IndexOf(FEntries[I].Diagnostic.FileName) < 0) then
      AFiles.Add(FEntries[I].Diagnostic.FileName);
end;

function TTyProblemsProjection.InProjectScope(const AFileName: string;
  AProjectUnits: TStrings): Boolean;
var
  I: Integer;
begin
  if not Assigned(AProjectUnits) then
    Exit(True);
  for I := 0 to AProjectUnits.Count - 1 do
    if (AProjectUnits[I] <> '') and
      SameFileName(AProjectUnits[I], AFileName) then
      Exit(True);
  Result := False;
end;

function TTyProblemsProjection.InBuildContext(
  const AEntry: TTyProblemEntry;
  const AProjectPath, AConfigurationName: string): Boolean;
begin
  if AEntry.BuildProjectPath = '' then
  begin
    if AProjectPath <> '' then
      Exit(False);
  end
  else
  begin
    if AProjectPath = '' then
      Exit(False);
    if not SameFileName(AEntry.BuildProjectPath, AProjectPath) then
      Exit(False);
  end;
  if not SameText(AEntry.BuildConfiguration, AConfigurationName) then
    Exit(False);
  Result := True;
end;

function TTyProblemsProjection.InFullContext(
  const AEntry: TTyProblemEntry;
  const AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
  AWidgetSet, ASubTarget, AToolchainFingerprint,
  AProfileName: string): Boolean;
begin
  if not InBuildContext(AEntry, AProjectPath, AConfigurationName) then
    Exit(False);
  if not SameText(AEntry.BuildTargetCpu, ATargetCpu) then
    Exit(False);
  if not SameText(AEntry.BuildTargetOs, ATargetOs) then
    Exit(False);
  if not SameText(AEntry.BuildWidgetSet, AWidgetSet) then
    Exit(False);
  if not SameText(AEntry.BuildSubTarget, ASubTarget) then
    Exit(False);
  if AEntry.BuildToolchainFingerprint <> AToolchainFingerprint then
    Exit(False);
  if not SameText(AEntry.BuildProfileName, AProfileName) then
    Exit(False);
  Result := True;
end;

function TTyProblemsProjection.InProducer(
  const AEntry: TTyProblemEntry;
  const AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
  AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
  AProducer: string): Boolean;
begin
  if not InFullContext(AEntry, AProjectPath, AConfigurationName,
    ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
    AToolchainFingerprint, AProfileName) then
    Exit(False);
  if not SameText(AEntry.BuildProducer, AProducer) then
    Exit(False);
  Result := True;
end;

function TTyProblemsProjection.InLifecycle(
  const AEntry: TTyProblemEntry;
  const AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
  AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
  AProducer, ALifetime: string): Boolean;
begin
  if not InProducer(AEntry, AProjectPath, AConfigurationName,
    ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
    AToolchainFingerprint, AProfileName, AProducer) then
    Exit(False);
  if not SameText(AEntry.BuildLifetime, ALifetime) then
    Exit(False);
  Result := True;
end;

procedure TTyProblemsProjection.CollectGroupFilesInBuildContext(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; AFiles: TStrings);
var
  I: Integer;
begin
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      InBuildContext(FEntries[I], AProjectPath, AConfigurationName) and
      (AFiles.IndexOf(FEntries[I].Diagnostic.FileName) < 0) then
      AFiles.Add(FEntries[I].Diagnostic.FileName);
end;

procedure TTyProblemsProjection.CollectGroupFilesInFullContext(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string; AFiles: TStrings);
var
  I: Integer;
begin
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      InFullContext(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName) and
      (AFiles.IndexOf(FEntries[I].Diagnostic.FileName) < 0) then
      AFiles.Add(FEntries[I].Diagnostic.FileName);
end;

procedure TTyProblemsProjection.CollectGroupFilesInProducer(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  AFiles: TStrings);
var
  I: Integer;
begin
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      InProducer(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer) and
      (AFiles.IndexOf(FEntries[I].Diagnostic.FileName) < 0) then
      AFiles.Add(FEntries[I].Diagnostic.FileName);
end;

procedure TTyProblemsProjection.CollectGroupFilesInLifecycle(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer, ALifetime: string;
  AFiles: TStrings);
var
  I: Integer;
begin
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      InLifecycle(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer, ALifetime) and
      (AFiles.IndexOf(FEntries[I].Diagnostic.FileName) < 0) then
      AFiles.Add(FEntries[I].Diagnostic.FileName);
end;

function TTyProblemsProjection.GroupCount(
  const ASeverities: TCompilerDiagnosticSeverities): Integer;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFiles(ASeverities, Files);
    Result := Files.Count;
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupFileName(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities): string;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFiles(ASeverities, Files);
    Result := Files[AGroup];
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupEntryCount(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities): Integer;
var
  Files: TStringList;
  I: Integer;
  Wanted: string;
begin
  Result := 0;
  Files := TStringList.Create;
  try
    CollectGroupFiles(ASeverities, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      (FEntries[I].Diagnostic.FileName = Wanted) then
      Inc(Result);
end;

function TTyProblemsProjection.GroupedEntry(AGroup, AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Files: TStringList;
  I: Integer;
  Seen: Integer;
  Wanted: string;
begin
  Result := False;
  Files := TStringList.Create;
  try
    CollectGroupFiles(ASeverities, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  Seen := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if FEntries[I].Diagnostic.FileName <> Wanted then
      Continue;
    if Seen = AEntry then
    begin
      ADiagnostic := FEntries[I].Diagnostic;
      AOutputRow := FEntries[I].OutputRow;
      Result := True;
      Exit;
    end;
    Inc(Seen);
  end;
end;

function TTyProblemsProjection.GroupedRowText(AGroup, AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities): string;
var
  Diagnostic: TCompilerDiagnostic;
  Entry: TTyProblemEntry;
  OutputRow: Integer;
begin
  Result := '';
  if not GroupedEntry(AGroup, AEntry, ASeverities, Diagnostic,
    OutputRow) then
    Exit;
  Entry.Diagnostic := Diagnostic;
  Entry.OutputRow := OutputRow;
  Result := EntryText(Entry);
end;

function TTyProblemsProjection.GroupHeaderText(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities): string;
var
  Wanted: string;
begin
  Wanted := GroupFileName(AGroup, ASeverities);
  Result := Wanted + ' (' +
    IntToStr(GroupEntryCount(AGroup, ASeverities)) + ')' +
    CollapsedSuffix(Wanted);
end;

function TTyProblemsProjection.TryMemoLine(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
begin
  Result := TryMemoLineInProject(AMemoLine, ASeverities, nil, AIsHeader,
    ADiagnostic, AOutputRow);
end;

function TTyProblemsProjection.GroupCountInProject(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings): Integer;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInProject(ASeverities, AProjectUnits, Files);
    Result := Files.Count;
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupFileNameInProject(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings): string;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInProject(ASeverities, AProjectUnits, Files);
    Result := Files[AGroup];
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupEntryCountInProject(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings): Integer;
var
  Files: TStringList;
  I: Integer;
  Wanted: string;
begin
  Result := 0;
  Files := TStringList.Create;
  try
    CollectGroupFilesInProject(ASeverities, AProjectUnits, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      (FEntries[I].Diagnostic.FileName = Wanted) then
      Inc(Result);
end;

function TTyProblemsProjection.GroupedEntryInProject(AGroup, AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings;
  out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Files: TStringList;
  I: Integer;
  Seen: Integer;
  Wanted: string;
begin
  Result := False;
  Files := TStringList.Create;
  try
    CollectGroupFilesInProject(ASeverities, AProjectUnits, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  Seen := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if FEntries[I].Diagnostic.FileName <> Wanted then
      Continue;
    if Seen = AEntry then
    begin
      ADiagnostic := FEntries[I].Diagnostic;
      AOutputRow := FEntries[I].OutputRow;
      Result := True;
      Exit;
    end;
    Inc(Seen);
  end;
end;

function TTyProblemsProjection.GroupedRowTextInProject(AGroup, AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings): string;
var
  Diagnostic: TCompilerDiagnostic;
  Entry: TTyProblemEntry;
  OutputRow: Integer;
begin
  Result := '';
  if not GroupedEntryInProject(AGroup, AEntry, ASeverities, AProjectUnits,
    Diagnostic, OutputRow) then
    Exit;
  Entry.Diagnostic := Diagnostic;
  Entry.OutputRow := OutputRow;
  Result := EntryText(Entry);
end;

function TTyProblemsProjection.GroupHeaderTextInProject(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings): string;
var
  Wanted: string;
begin
  Wanted := GroupFileNameInProject(AGroup, ASeverities, AProjectUnits);
  Result := Wanted +
    ' (' + IntToStr(GroupEntryCountInProject(AGroup, ASeverities,
    AProjectUnits)) + ')' + CollapsedSuffix(Wanted);
end;

function TTyProblemsProjection.TryMemoLineInProject(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings;
  out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInProject(ASeverities, AProjectUnits) - 1 do
  begin
    Wanted := GroupFileNameInProject(Group, ASeverities, AProjectUnits);
    if Cursor = AMemoLine then
    begin
      AIsHeader := True;
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInProject(Group, ASeverities,
      AProjectUnits) - 1 do
    begin
      if Cursor = AMemoLine then
      begin
        Result := GroupedEntryInProject(Group, Entry, ASeverities,
          AProjectUnits, ADiagnostic, AOutputRow);
        AIsHeader := not Result;
        Exit;
      end;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.ToggleMemoHeaderInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInProject(ASeverities, AProjectUnits) - 1 do
  begin
    Wanted := GroupFileNameInProject(Group, ASeverities, AProjectUnits);
    if Cursor = AMemoLine then
    begin
      ToggleGroupCollapsed(Wanted);
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInProject(Group, ASeverities,
      AProjectUnits) - 1 do
    begin
      if Cursor = AMemoLine then
        Exit;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.TryMemoBatchIdentityInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out ABatchIdentity: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ABatchIdentity := 0;
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ABatchIdentity := FEntries[Slot].BatchIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoStableIdentityInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out AStableIdentity: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AStableIdentity := '';
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AStableIdentity := FEntries[Slot].StableIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoCodeInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out ACode: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ACode := '';
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ACode := FEntries[Slot].Diagnostic.Code;
  Result := True;
end;

function TTyProblemsProjection.TryMemoOperationInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out AOperation: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AOperation := '';
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AOperation := FEntries[Slot].OwningOperation;
  Result := True;
end;

function TTyProblemsProjection.TryMemoLiveSessionInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out ALiveSession: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ALiveSession := '';
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ALiveSession := FEntries[Slot].LiveSession;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRangeEndInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out AEndLine, AEndColumn: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AEndLine := 0;
  AEndColumn := 0;
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AEndLine := FEntries[Slot].Diagnostic.EndLine;
  AEndColumn := FEntries[Slot].Diagnostic.EndColumn;
  Result := True;
end;

function TTyProblemsProjection.SlotRelatedCount(ASlot: Integer): Integer;
begin
  Result := Length(FEntries[ASlot].RelatedLocations);
end;

function TTyProblemsProjection.TrySlotRelated(ASlot,
  ARelatedIndex: Integer; out ARelated: TTyRelatedLocation): Boolean;
begin
  ClearRelated(ARelated);
  Result := False;
  if (ASlot < 0) or (ASlot >= Length(FEntries)) then
    Exit;
  if (ARelatedIndex < 0) or
    (ARelatedIndex >= Length(FEntries[ASlot].RelatedLocations)) then
    Exit;
  ARelated := FEntries[ASlot].RelatedLocations[ARelatedIndex];
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedCountInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out ARelatedCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ARelatedCount := 0;
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ARelatedCount := SlotRelatedCount(Slot);
  Result := True;
end;

function TTyProblemsProjection.TryMemoTagCountInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out ATagCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ATagCount := 0;
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ATagCount := Length(FEntries[Slot].Tags);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasTagInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const ATag: string;
  out AHasTag: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasTag := False;
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasTag := SlotHasTag(Slot, ATag);
  Result := True;
end;

function TTyProblemsProjection.TryMemoFixCountInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out AFixCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AFixCount := 0;
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AFixCount := Length(FEntries[Slot].Fixes);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasFixInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AFix: string;
  out AHasFix: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasFix := False;
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasFix := SlotHasFix(Slot, AFix);
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedLocationInProject(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; ARelatedIndex: Integer;
  out ARelated: TTyRelatedLocation): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ClearRelated(ARelated);
  Result := False;
  if not TryMemoLineInProject(AMemoLine, ASeverities, AProjectUnits,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  Result := TrySlotRelated(Slot, ARelatedIndex, ARelated);
end;

procedure TTyProblemsProjection.ProblemTotals(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; out AErrors, AWarnings: Integer);
var
  I: Integer;
begin
  AErrors := 0;
  AWarnings := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if FEntries[I].Diagnostic.Severity in [cdsError, cdsFatal] then
      Inc(AErrors)
    else if FEntries[I].Diagnostic.Severity = cdsWarning then
      Inc(AWarnings);
  end;
end;

function TTyProblemsProjection.GroupCountInBuildContext(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string): Integer;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInBuildContext(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, Files);
    Result := Files.Count;
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupFileNameInBuildContext(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string): string;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInBuildContext(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, Files);
    Result := Files[AGroup];
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupEntryCountInBuildContext(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string): Integer;
var
  Files: TStringList;
  I: Integer;
  Wanted: string;
begin
  Result := 0;
  Files := TStringList.Create;
  try
    CollectGroupFilesInBuildContext(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      InBuildContext(FEntries[I], AProjectPath, AConfigurationName) and
      (FEntries[I].Diagnostic.FileName = Wanted) then
      Inc(Result);
end;

function TTyProblemsProjection.GroupedEntryInBuildContext(AGroup,
  AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string;
  out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Files: TStringList;
  I: Integer;
  Seen: Integer;
  Wanted: string;
begin
  Result := False;
  Files := TStringList.Create;
  try
    CollectGroupFilesInBuildContext(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  Seen := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if not InBuildContext(FEntries[I], AProjectPath, AConfigurationName) then
      Continue;
    if FEntries[I].Diagnostic.FileName <> Wanted then
      Continue;
    if Seen = AEntry then
    begin
      ADiagnostic := FEntries[I].Diagnostic;
      AOutputRow := FEntries[I].OutputRow;
      Result := True;
      Exit;
    end;
    Inc(Seen);
  end;
end;

function TTyProblemsProjection.GroupedRowTextInBuildContext(AGroup,
  AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string): string;
var
  Diagnostic: TCompilerDiagnostic;
  Entry: TTyProblemEntry;
  OutputRow: Integer;
begin
  Result := '';
  if not GroupedEntryInBuildContext(AGroup, AEntry, ASeverities,
    AProjectUnits, AProjectPath, AConfigurationName, Diagnostic,
    OutputRow) then
    Exit;
  Entry.Diagnostic := Diagnostic;
  Entry.OutputRow := OutputRow;
  Result := EntryText(Entry);
end;

function TTyProblemsProjection.GroupHeaderTextInBuildContext(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string): string;
var
  Wanted: string;
begin
  Wanted := GroupFileNameInBuildContext(AGroup, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName);
  Result := Wanted + ' (' +
    IntToStr(GroupEntryCountInBuildContext(AGroup, ASeverities,
    AProjectUnits, AProjectPath, AConfigurationName)) + ')' +
    CollapsedSuffix(Wanted);
end;

function TTyProblemsProjection.TryMemoLineInBuildContext(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string;
  out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInBuildContext(ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName) - 1 do
  begin
    Wanted := GroupFileNameInBuildContext(Group, ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName);
    if Cursor = AMemoLine then
    begin
      AIsHeader := True;
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInBuildContext(Group, ASeverities,
      AProjectUnits, AProjectPath, AConfigurationName) - 1 do
    begin
      if Cursor = AMemoLine then
      begin
        Result := GroupedEntryInBuildContext(Group, Entry, ASeverities,
          AProjectUnits, AProjectPath, AConfigurationName, ADiagnostic,
          AOutputRow);
        AIsHeader := not Result;
        Exit;
      end;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.ToggleMemoHeaderInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInBuildContext(ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName) - 1 do
  begin
    Wanted := GroupFileNameInBuildContext(Group, ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName);
    if Cursor = AMemoLine then
    begin
      ToggleGroupCollapsed(Wanted);
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInBuildContext(Group, ASeverities,
      AProjectUnits, AProjectPath, AConfigurationName) - 1 do
    begin
      if Cursor = AMemoLine then
        Exit;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.TryMemoBatchIdentityInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out ABatchIdentity: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ABatchIdentity := 0;
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ABatchIdentity := FEntries[Slot].BatchIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoStableIdentityInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out AStableIdentity: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AStableIdentity := '';
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AStableIdentity := FEntries[Slot].StableIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoCodeInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out ACode: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ACode := '';
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ACode := FEntries[Slot].Diagnostic.Code;
  Result := True;
end;

function TTyProblemsProjection.TryMemoOperationInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out AOperation: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AOperation := '';
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AOperation := FEntries[Slot].OwningOperation;
  Result := True;
end;

function TTyProblemsProjection.TryMemoLiveSessionInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out ALiveSession: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ALiveSession := '';
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ALiveSession := FEntries[Slot].LiveSession;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRangeEndInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out AEndLine, AEndColumn: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AEndLine := 0;
  AEndColumn := 0;
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AEndLine := FEntries[Slot].Diagnostic.EndLine;
  AEndColumn := FEntries[Slot].Diagnostic.EndColumn;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedCountInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out ARelatedCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ARelatedCount := 0;
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ARelatedCount := SlotRelatedCount(Slot);
  Result := True;
end;

function TTyProblemsProjection.TryMemoTagCountInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out ATagCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ATagCount := 0;
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ATagCount := Length(FEntries[Slot].Tags);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasTagInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; const ATag: string;
  out AHasTag: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasTag := False;
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasTag := SlotHasTag(Slot, ATag);
  Result := True;
end;

function TTyProblemsProjection.TryMemoFixCountInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out AFixCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AFixCount := 0;
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AFixCount := Length(FEntries[Slot].Fixes);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasFixInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; const AFix: string;
  out AHasFix: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasFix := False;
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasFix := SlotHasFix(Slot, AFix);
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedLocationInBuildContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; ARelatedIndex: Integer;
  out ARelated: TTyRelatedLocation): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ClearRelated(ARelated);
  Result := False;
  if not TryMemoLineInBuildContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, IsHeader, Diagnostic,
    OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  Result := TrySlotRelated(Slot, ARelatedIndex, ARelated);
end;

procedure TTyProblemsProjection.ProblemTotalsInBuildContext(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath,
  AConfigurationName: string; out AErrors, AWarnings: Integer);
var
  I: Integer;
begin
  AErrors := 0;
  AWarnings := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if not InBuildContext(FEntries[I], AProjectPath, AConfigurationName) then
      Continue;
    if FEntries[I].Diagnostic.Severity in [cdsError, cdsFatal] then
      Inc(AErrors)
    else if FEntries[I].Diagnostic.Severity = cdsWarning then
      Inc(AWarnings);
  end;
end;

function TTyProblemsProjection.GroupCountInFullContext(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string): Integer;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInFullContext(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      Files);
    Result := Files.Count;
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupFileNameInFullContext(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string): string;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInFullContext(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      Files);
    Result := Files[AGroup];
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupEntryCountInFullContext(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string): Integer;
var
  Files: TStringList;
  I: Integer;
  Wanted: string;
begin
  Result := 0;
  Files := TStringList.Create;
  try
    CollectGroupFilesInFullContext(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      InFullContext(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName) and
      (FEntries[I].Diagnostic.FileName = Wanted) then
      Inc(Result);
end;

function TTyProblemsProjection.GroupedEntryInFullContext(AGroup,
  AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Files: TStringList;
  I: Integer;
  Seen: Integer;
  Wanted: string;
begin
  Result := False;
  Files := TStringList.Create;
  try
    CollectGroupFilesInFullContext(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  Seen := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if not InFullContext(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName) then
      Continue;
    if FEntries[I].Diagnostic.FileName <> Wanted then
      Continue;
    if Seen = AEntry then
    begin
      ADiagnostic := FEntries[I].Diagnostic;
      AOutputRow := FEntries[I].OutputRow;
      Result := True;
      Exit;
    end;
    Inc(Seen);
  end;
end;

function TTyProblemsProjection.GroupedRowTextInFullContext(AGroup,
  AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string): string;
var
  Diagnostic: TCompilerDiagnostic;
  Entry: TTyProblemEntry;
  OutputRow: Integer;
begin
  Result := '';
  if not GroupedEntryInFullContext(AGroup, AEntry, ASeverities,
    AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
    ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
    AProfileName, Diagnostic, OutputRow) then
    Exit;
  Entry.Diagnostic := Diagnostic;
  Entry.OutputRow := OutputRow;
  Result := EntryText(Entry);
end;

function TTyProblemsProjection.GroupHeaderTextInFullContext(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string): string;
var
  Wanted: string;
begin
  Wanted := GroupFileNameInFullContext(AGroup, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName);
  Result := Wanted + ' (' +
    IntToStr(GroupEntryCountInFullContext(AGroup, ASeverities,
    AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
    ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
    AProfileName)) + ')' + CollapsedSuffix(Wanted);
end;

function TTyProblemsProjection.TryMemoLineInFullContext(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInFullContext(ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName) - 1 do
  begin
    Wanted := GroupFileNameInFullContext(Group, ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
      ASubTarget, AToolchainFingerprint, AProfileName);
    if Cursor = AMemoLine then
    begin
      AIsHeader := True;
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInFullContext(Group, ASeverities,
      AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
      ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
      AProfileName) - 1 do
    begin
      if Cursor = AMemoLine then
      begin
        Result := GroupedEntryInFullContext(Group, Entry, ASeverities,
          AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
          ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
          AProfileName, ADiagnostic, AOutputRow);
        AIsHeader := not Result;
        Exit;
      end;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.ToggleMemoHeaderInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInFullContext(ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName) - 1 do
  begin
    Wanted := GroupFileNameInFullContext(Group, ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
      ASubTarget, AToolchainFingerprint, AProfileName);
    if Cursor = AMemoLine then
    begin
      ToggleGroupCollapsed(Wanted);
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInFullContext(Group, ASeverities,
      AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
      ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
      AProfileName) - 1 do
    begin
      if Cursor = AMemoLine then
        Exit;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.TryMemoBatchIdentityInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out ABatchIdentity: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ABatchIdentity := 0;
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ABatchIdentity := FEntries[Slot].BatchIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoStableIdentityInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out AStableIdentity: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AStableIdentity := '';
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AStableIdentity := FEntries[Slot].StableIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoCodeInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out ACode: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ACode := '';
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ACode := FEntries[Slot].Diagnostic.Code;
  Result := True;
end;

function TTyProblemsProjection.TryMemoOperationInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out AOperation: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AOperation := '';
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AOperation := FEntries[Slot].OwningOperation;
  Result := True;
end;

function TTyProblemsProjection.TryMemoLiveSessionInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out ALiveSession: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ALiveSession := '';
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ALiveSession := FEntries[Slot].LiveSession;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRangeEndInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out AEndLine, AEndColumn: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AEndLine := 0;
  AEndColumn := 0;
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AEndLine := FEntries[Slot].Diagnostic.EndLine;
  AEndColumn := FEntries[Slot].Diagnostic.EndColumn;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedCountInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out ARelatedCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ARelatedCount := 0;
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ARelatedCount := SlotRelatedCount(Slot);
  Result := True;
end;

function TTyProblemsProjection.TryMemoTagCountInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out ATagCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ATagCount := 0;
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ATagCount := Length(FEntries[Slot].Tags);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasTagInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string; const ATag: string;
  out AHasTag: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasTag := False;
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasTag := SlotHasTag(Slot, ATag);
  Result := True;
end;

function TTyProblemsProjection.TryMemoFixCountInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out AFixCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AFixCount := 0;
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AFixCount := Length(FEntries[Slot].Fixes);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasFixInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string; const AFix: string;
  out AHasFix: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasFix := False;
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasFix := SlotHasFix(Slot, AFix);
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedLocationInFullContext(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string; ARelatedIndex: Integer;
  out ARelated: TTyRelatedLocation): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ClearRelated(ARelated);
  Result := False;
  if not TryMemoLineInFullContext(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, IsHeader,
    Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  Result := TrySlotRelated(Slot, ARelatedIndex, ARelated);
end;

procedure TTyProblemsProjection.ProblemTotalsInFullContext(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName: string;
  out AErrors, AWarnings: Integer);
var
  I: Integer;
begin
  AErrors := 0;
  AWarnings := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if not InFullContext(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName) then
      Continue;
    if FEntries[I].Diagnostic.Severity in [cdsError, cdsFatal] then
      Inc(AErrors)
    else if FEntries[I].Diagnostic.Severity = cdsWarning then
      Inc(AWarnings);
  end;
end;

function TTyProblemsProjection.GroupCountInProducer(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string): Integer;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInProducer(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, Files);
    Result := Files.Count;
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupFileNameInProducer(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string): string;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInProducer(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, Files);
    Result := Files[AGroup];
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupEntryCountInProducer(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string): Integer;
var
  Files: TStringList;
  I: Integer;
  Wanted: string;
begin
  Result := 0;
  Files := TStringList.Create;
  try
    CollectGroupFilesInProducer(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      InProducer(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer) and
      (FEntries[I].Diagnostic.FileName = Wanted) then
      Inc(Result);
end;

function TTyProblemsProjection.GroupedEntryInProducer(AGroup,
  AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Files: TStringList;
  I: Integer;
  Seen: Integer;
  Wanted: string;
begin
  Result := False;
  Files := TStringList.Create;
  try
    CollectGroupFilesInProducer(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  Seen := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if not InProducer(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer) then
      Continue;
    if FEntries[I].Diagnostic.FileName <> Wanted then
      Continue;
    if Seen = AEntry then
    begin
      ADiagnostic := FEntries[I].Diagnostic;
      AOutputRow := FEntries[I].OutputRow;
      Result := True;
      Exit;
    end;
    Inc(Seen);
  end;
end;

function TTyProblemsProjection.GroupedRowTextInProducer(AGroup,
  AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string): string;
var
  Diagnostic: TCompilerDiagnostic;
  Entry: TTyProblemEntry;
  OutputRow: Integer;
begin
  Result := '';
  if not GroupedEntryInProducer(AGroup, AEntry, ASeverities,
    AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
    ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
    AProfileName, AProducer, Diagnostic, OutputRow) then
    Exit;
  Entry.Diagnostic := Diagnostic;
  Entry.OutputRow := OutputRow;
  Result := EntryText(Entry);
end;

function TTyProblemsProjection.GroupHeaderTextInProducer(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string): string;
var
  Wanted: string;
begin
  Wanted := GroupFileNameInProducer(AGroup, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer);
  Result := Wanted + ' (' +
    IntToStr(GroupEntryCountInProducer(AGroup, ASeverities,
    AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
    ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
    AProfileName, AProducer)) + ')' + CollapsedSuffix(Wanted);
end;

function TTyProblemsProjection.TryMemoLineInProducer(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInProducer(ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer) - 1 do
  begin
    Wanted := GroupFileNameInProducer(Group, ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
      ASubTarget, AToolchainFingerprint, AProfileName, AProducer);
    if Cursor = AMemoLine then
    begin
      AIsHeader := True;
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInProducer(Group, ASeverities,
      AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
      ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
      AProfileName, AProducer) - 1 do
    begin
      if Cursor = AMemoLine then
      begin
        Result := GroupedEntryInProducer(Group, Entry, ASeverities,
          AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
          ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
          AProfileName, AProducer, ADiagnostic, AOutputRow);
        AIsHeader := not Result;
        Exit;
      end;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.ToggleMemoHeaderInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInProducer(ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer) - 1 do
  begin
    Wanted := GroupFileNameInProducer(Group, ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
      ASubTarget, AToolchainFingerprint, AProfileName, AProducer);
    if Cursor = AMemoLine then
    begin
      ToggleGroupCollapsed(Wanted);
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInProducer(Group, ASeverities,
      AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
      ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
      AProfileName, AProducer) - 1 do
    begin
      if Cursor = AMemoLine then
        Exit;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.TryMemoBatchIdentityInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out ABatchIdentity: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ABatchIdentity := 0;
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ABatchIdentity := FEntries[Slot].BatchIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoStableIdentityInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out AStableIdentity: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AStableIdentity := '';
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AStableIdentity := FEntries[Slot].StableIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoCodeInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out ACode: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ACode := '';
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ACode := FEntries[Slot].Diagnostic.Code;
  Result := True;
end;

function TTyProblemsProjection.TryMemoOperationInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out AOperation: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AOperation := '';
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AOperation := FEntries[Slot].OwningOperation;
  Result := True;
end;

function TTyProblemsProjection.TryMemoLiveSessionInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out ALiveSession: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ALiveSession := '';
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ALiveSession := FEntries[Slot].LiveSession;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRangeEndInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out AEndLine, AEndColumn: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AEndLine := 0;
  AEndColumn := 0;
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AEndLine := FEntries[Slot].Diagnostic.EndLine;
  AEndColumn := FEntries[Slot].Diagnostic.EndColumn;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedCountInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out ARelatedCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ARelatedCount := 0;
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ARelatedCount := SlotRelatedCount(Slot);
  Result := True;
end;

function TTyProblemsProjection.TryMemoTagCountInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out ATagCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ATagCount := 0;
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ATagCount := Length(FEntries[Slot].Tags);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasTagInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  const ATag: string; out AHasTag: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasTag := False;
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasTag := SlotHasTag(Slot, ATag);
  Result := True;
end;

function TTyProblemsProjection.TryMemoFixCountInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out AFixCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AFixCount := 0;
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AFixCount := Length(FEntries[Slot].Fixes);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasFixInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  const AFix: string; out AHasFix: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasFix := False;
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasFix := SlotHasFix(Slot, AFix);
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedLocationInProducer(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  ARelatedIndex: Integer;
  out ARelated: TTyRelatedLocation): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ClearRelated(ARelated);
  Result := False;
  if not TryMemoLineInProducer(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  Result := TrySlotRelated(Slot, ARelatedIndex, ARelated);
end;

procedure TTyProblemsProjection.ProblemTotalsInProducer(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer: string;
  out AErrors, AWarnings: Integer);
var
  I: Integer;
begin
  AErrors := 0;
  AWarnings := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if not InProducer(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer) then
      Continue;
    if FEntries[I].Diagnostic.Severity in [cdsError, cdsFatal] then
      Inc(AErrors)
    else if FEntries[I].Diagnostic.Severity = cdsWarning then
      Inc(AWarnings);
  end;
end;

function TTyProblemsProjection.GroupCountInLifecycle(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string): Integer;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInLifecycle(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, ALifetime, Files);
    Result := Files.Count;
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupFileNameInLifecycle(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string): string;
var
  Files: TStringList;
begin
  Files := TStringList.Create;
  try
    CollectGroupFilesInLifecycle(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, ALifetime, Files);
    Result := Files[AGroup];
  finally
    Files.Free;
  end;
end;

function TTyProblemsProjection.GroupEntryCountInLifecycle(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string): Integer;
var
  Files: TStringList;
  I: Integer;
  Wanted: string;
begin
  Result := 0;
  Files := TStringList.Create;
  try
    CollectGroupFilesInLifecycle(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, ALifetime, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  for I := 0 to High(FEntries) do
    if (FEntries[I].Diagnostic.Severity in ASeverities) and
      InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) and
      InLifecycle(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer, ALifetime) and
      (FEntries[I].Diagnostic.FileName = Wanted) then
      Inc(Result);
end;

function TTyProblemsProjection.GroupedEntryInLifecycle(AGroup,
  AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string;
  out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Files: TStringList;
  I: Integer;
  Seen: Integer;
  Wanted: string;
begin
  Result := False;
  Files := TStringList.Create;
  try
    CollectGroupFilesInLifecycle(ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs,
      AWidgetSet, ASubTarget, AToolchainFingerprint, AProfileName,
      AProducer, ALifetime, Files);
    Wanted := Files[AGroup];
  finally
    Files.Free;
  end;
  Seen := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if not InLifecycle(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer, ALifetime) then
      Continue;
    if FEntries[I].Diagnostic.FileName <> Wanted then
      Continue;
    if Seen = AEntry then
    begin
      ADiagnostic := FEntries[I].Diagnostic;
      AOutputRow := FEntries[I].OutputRow;
      Result := True;
      Exit;
    end;
    Inc(Seen);
  end;
end;

function TTyProblemsProjection.GroupedRowTextInLifecycle(AGroup,
  AEntry: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string): string;
var
  Diagnostic: TCompilerDiagnostic;
  Entry: TTyProblemEntry;
  OutputRow: Integer;
begin
  Result := '';
  if not GroupedEntryInLifecycle(AGroup, AEntry, ASeverities,
    AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
    ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
    AProfileName, AProducer, ALifetime, Diagnostic, OutputRow) then
    Exit;
  Entry.Diagnostic := Diagnostic;
  Entry.OutputRow := OutputRow;
  Result := EntryText(Entry);
end;

function TTyProblemsProjection.GroupHeaderTextInLifecycle(AGroup: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string): string;
var
  Wanted: string;
begin
  Wanted := GroupFileNameInLifecycle(AGroup, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime);
  Result := Wanted + ' (' +
    IntToStr(GroupEntryCountInLifecycle(AGroup, ASeverities,
    AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
    ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
    AProfileName, AProducer, ALifetime)) + ')' +
    CollapsedSuffix(Wanted);
end;

function TTyProblemsProjection.TryMemoLineInLifecycle(AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string;
  out AIsHeader: Boolean; out ADiagnostic: TCompilerDiagnostic;
  out AOutputRow: Integer): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInLifecycle(ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime) - 1 do
  begin
    Wanted := GroupFileNameInLifecycle(Group, ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
      ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
      ALifetime);
    if Cursor = AMemoLine then
    begin
      AIsHeader := True;
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInLifecycle(Group, ASeverities,
      AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
      ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
      AProfileName, AProducer, ALifetime) - 1 do
    begin
      if Cursor = AMemoLine then
      begin
        Result := GroupedEntryInLifecycle(Group, Entry, ASeverities,
          AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
          ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
          AProfileName, AProducer, ALifetime, ADiagnostic, AOutputRow);
        AIsHeader := not Result;
        Exit;
      end;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.ToggleMemoHeaderInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string): Boolean;
var
  Cursor: Integer;
  Entry: Integer;
  Group: Integer;
  Wanted: string;
begin
  Result := False;
  Cursor := 0;
  for Group := 0 to GroupCountInLifecycle(ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime) - 1 do
  begin
    Wanted := GroupFileNameInLifecycle(Group, ASeverities, AProjectUnits,
      AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
      ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
      ALifetime);
    if Cursor = AMemoLine then
    begin
      ToggleGroupCollapsed(Wanted);
      Result := True;
      Exit;
    end;
    Inc(Cursor);
    if IsCollapsedFile(Wanted) then
      Continue;
    for Entry := 0 to GroupEntryCountInLifecycle(Group, ASeverities,
      AProjectUnits, AProjectPath, AConfigurationName, ATargetCpu,
      ATargetOs, AWidgetSet, ASubTarget, AToolchainFingerprint,
      AProfileName, AProducer, ALifetime) - 1 do
    begin
      if Cursor = AMemoLine then
        Exit;
      Inc(Cursor);
    end;
  end;
end;

function TTyProblemsProjection.TryMemoBatchIdentityInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out ABatchIdentity: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ABatchIdentity := 0;
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ABatchIdentity := FEntries[Slot].BatchIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoStableIdentityInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out AStableIdentity: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AStableIdentity := '';
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AStableIdentity := FEntries[Slot].StableIdentity;
  Result := True;
end;

function TTyProblemsProjection.TryMemoCodeInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out ACode: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ACode := '';
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ACode := FEntries[Slot].Diagnostic.Code;
  Result := True;
end;

function TTyProblemsProjection.TryMemoOperationInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out AOperation: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AOperation := '';
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AOperation := FEntries[Slot].OwningOperation;
  Result := True;
end;

function TTyProblemsProjection.TryMemoLiveSessionInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out ALiveSession: string): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ALiveSession := '';
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ALiveSession := FEntries[Slot].LiveSession;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRangeEndInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out AEndLine, AEndColumn: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AEndLine := 0;
  AEndColumn := 0;
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AEndLine := FEntries[Slot].Diagnostic.EndLine;
  AEndColumn := FEntries[Slot].Diagnostic.EndColumn;
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedCountInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out ARelatedCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ARelatedCount := 0;
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ARelatedCount := SlotRelatedCount(Slot);
  Result := True;
end;

function TTyProblemsProjection.TryMemoTagCountInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out ATagCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ATagCount := 0;
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  ATagCount := Length(FEntries[Slot].Tags);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasTagInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; const ATag: string;
  out AHasTag: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasTag := False;
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasTag := SlotHasTag(Slot, ATag);
  Result := True;
end;

function TTyProblemsProjection.TryMemoFixCountInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; out AFixCount: Integer): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AFixCount := 0;
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AFixCount := Length(FEntries[Slot].Fixes);
  Result := True;
end;

function TTyProblemsProjection.TryMemoHasFixInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; const AFix: string;
  out AHasFix: Boolean): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  AHasFix := False;
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  AHasFix := SlotHasFix(Slot, AFix);
  Result := True;
end;

function TTyProblemsProjection.TryMemoRelatedLocationInLifecycle(
  AMemoLine: Integer;
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string; ARelatedIndex: Integer;
  out ARelated: TTyRelatedLocation): Boolean;
var
  Diagnostic: TCompilerDiagnostic;
  IsHeader: Boolean;
  OutputRow: Integer;
  Slot: Integer;
begin
  ClearRelated(ARelated);
  Result := False;
  if not TryMemoLineInLifecycle(AMemoLine, ASeverities, AProjectUnits,
    AProjectPath, AConfigurationName, ATargetCpu, ATargetOs, AWidgetSet,
    ASubTarget, AToolchainFingerprint, AProfileName, AProducer,
    ALifetime, IsHeader, Diagnostic, OutputRow) then
    Exit;
  if IsHeader then
    Exit;
  Slot := SlotForIdentity(OutputRow, Diagnostic);
  if Slot < 0 then
    Exit;
  Result := TrySlotRelated(Slot, ARelatedIndex, ARelated);
end;

procedure TTyProblemsProjection.ProblemTotalsInLifecycle(
  const ASeverities: TCompilerDiagnosticSeverities;
  AProjectUnits: TStrings; const AProjectPath, AConfigurationName,
  ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
  AToolchainFingerprint, AProfileName, AProducer,
  ALifetime: string;
  out AErrors, AWarnings: Integer);
var
  I: Integer;
begin
  AErrors := 0;
  AWarnings := 0;
  for I := 0 to High(FEntries) do
  begin
    if not (FEntries[I].Diagnostic.Severity in ASeverities) then
      Continue;
    if not InProjectScope(FEntries[I].Diagnostic.FileName, AProjectUnits) then
      Continue;
    if not InLifecycle(FEntries[I], AProjectPath, AConfigurationName,
      ATargetCpu, ATargetOs, AWidgetSet, ASubTarget,
      AToolchainFingerprint, AProfileName, AProducer, ALifetime) then
      Continue;
    if FEntries[I].Diagnostic.Severity in [cdsError, cdsFatal] then
      Inc(AErrors)
    else if FEntries[I].Diagnostic.Severity = cdsWarning then
      Inc(AWarnings);
  end;
end;

end.
