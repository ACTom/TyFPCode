unit test_builtintemplates;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.create.manifest, tyfpcode.create.plan,
  tyfpcode.create.builtin, tyControls.Design.FormTemplate,
  test_designerharness, test_support;

type
  TRecordingOpener = class(TInterfacedObject, ITyCreatedDocumentOpener)
  public
    Designed: TStringList;
    Opened: TStringList;
    constructor Create;
    destructor Destroy; override;
    procedure OpenDocument(const AFullPath: string);
    procedure OpenDesigner(const AFullPath: string);
  end;

  TFailingGraphTarget = class(TInterfacedObject, ITyGraphApplyTarget)
  public
    FailRelPath: string;
    AppliedUnits: Integer;
    procedure AddUnit(const ARelPath, AUnitName: string);
    procedure AddDependency(const APackageId, AVersion: string);
  end;

  TBuiltinTemplatesTests = class(TTestCase)
  private
    FRoot: string;
    function StagingDir: string;
    function TargetDir: string;
    function NewCatalog: TTyTemplateCatalog;
    function PlanIsClean(const APlan: TTyGenerationPlan;
      const ATarget: string): Boolean;
    function ReadTarget(const AName: string): RawByteString;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ConsoleProjectResolvesToCommittablePlan;
    procedure AllAvailableBuiltinsValidateClean;
    procedure UnitWithTestAddsSemanticallyRelatedItems;
    procedure VisualTemplatesAreLiveInThisRow;
    procedure PostActionOpensNothingBeforeCommitSucceeds;
    procedure BuiltinGraphEditsRouteThroughTheSeam;
    procedure NilTargetLeavesEditsPending;
    procedure PostActionPolicyPinsPresentationOnlyVersusAuthorized;
    procedure ScriptCarryingActionsRequireAuthorizationOrRefuse;
    procedure FlowFollowsSelectSearchInputPreviewCommitOrder;
    procedure TypedInputsKeepTheirKindsThroughPlanning;
    procedure SearchFindsAssetsByNameAndId;
    procedure GraphApplyFailureRestoresFilesAndJournalsRollback;
    procedure RefusedPostActionsOpenNothingAndAreNotPending;
    procedure BuiltinDependenciesAreVersionless;
    procedure TyControlsApplicationValidatesClean;
    procedure GeneratedFormLfmLoadsInTask4Host;
    procedure EveryDesignedItemLoadsInTheHost;
    procedure TheTyControlsItemsAreTheOnesItRegisters;
    procedure NonTyControlsVisualStillRefusesNamingTheHost;
  end;

implementation

constructor TRecordingOpener.Create;
begin
  inherited Create;
  Opened := TStringList.Create;
  Designed := TStringList.Create;
end;

destructor TRecordingOpener.Destroy;
begin
  Designed.Free;
  Opened.Free;
  inherited Destroy;
end;

procedure TRecordingOpener.OpenDesigner(const AFullPath: string);
begin
  Designed.Add(AFullPath);
end;

procedure TRecordingOpener.OpenDocument(const AFullPath: string);
begin
  Opened.Add(AFullPath);
end;

procedure TFailingGraphTarget.AddUnit(const ARelPath,
  AUnitName: string);
begin
  if SameText(ARelPath, FailRelPath) then
    raise Exception.Create('graph-apply-fails on ' + ARelPath);
  Inc(AppliedUnits);
end;

procedure TFailingGraphTarget.AddDependency(const APackageId,
  AVersion: string);
begin
end;

procedure TBuiltinTemplatesTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-builtin-');
end;

procedure TBuiltinTemplatesTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the builtin temp directory is removed: ' +
    FailedPath, Removed);
end;

function TBuiltinTemplatesTests.StagingDir: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'staging';
end;

function TBuiltinTemplatesTests.TargetDir: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'target';
end;

function TBuiltinTemplatesTests.NewCatalog: TTyTemplateCatalog;
begin
  Result := TTyTemplateCatalog.Create;
  RegisterBuiltinTemplates(Result);
end;

function TBuiltinTemplatesTests.PlanIsClean(
  const APlan: TTyGenerationPlan; const ATarget: string): Boolean;
var
  Validation: TTyPlanValidation;
  Validator: TTyPlanValidator;
begin
  Validator := TTyPlanValidator.Create;
  try
    Validation := Validator.Validate(APlan, ATarget);
    Result := Validation.IsValid;
  finally
    Validator.Free;
  end;
end;

function TBuiltinTemplatesTests.ReadTarget(
  const AName: string): RawByteString;
begin
  Result := ReadTestFile(IncludeTrailingPathDelimiter(TargetDir) +
    AName);
end;

procedure TBuiltinTemplatesTests.ConsoleProjectResolvesToCommittablePlan;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
  Preview: TStringList;
  Result: TTyCreationResult;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the console template selects',
        Flow.SelectTemplate(BuiltinConsoleId, Error));
      AssertTrue('the project name accepts',
        Flow.SetInput('ProjectName', 'MyConsole', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the console plan builds: ' + Error,
          Plan <> nil);
        AssertTrue('the console plan is resolved', Plan.IsResolved);
        AssertTrue('the console plan carries its program',
          Plan.FileCount >= 3);
        AssertEquals('the console plan carries one graph edit', 1,
          Plan.GraphEditCount);
        AssertEquals('the console plan carries one post action', 1,
          Plan.PostActionCount);
        Preview := Flow.PreviewPlan(Plan);
        try
          AssertTrue('the preview names the program',
            Pos('MyConsole.lpr', Preview.Text) > 0);
          AssertTrue('the preview names the unit',
            Pos('mainunit.pas', Preview.Text) > 0);
        finally
          Preview.Free;
        end;
        AssertTrue('the console plan validates clean',
          PlanIsClean(Plan, TargetDir));
        AssertEquals('building opens nothing', 0, Opener.Opened.Count);
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertTrue('the console commit succeeds: ' + Result.Error,
          Result.Success);
        AssertEquals('one document opens after commit', 1,
          Result.OpenedDocuments);
        AssertEquals('the opener records one document', 1,
          Opener.Opened.Count);
        AssertTrue('the opened document is the project',
          Pos('MyConsole.lpi', Opener.Opened[0]) > 0);
        AssertTrue('the program lands on disk',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'MyConsole.lpr'));
        AssertTrue('the program names its project',
          Pos('MyConsole', string(ReadTarget('MyConsole.lpr'))) > 0);
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.AllAvailableBuiltinsValidateClean;
const
  Ids: array[0..15] of string = (BuiltinConsoleId, BuiltinLibraryId,
    BuiltinPackageId, BuiltinTestProjectId, BuiltinEmptyProjectId,
    BuiltinUnitId, BuiltinUnitWithTestId, BuiltinVisualApplicationId,
    BuiltinVisualFormId, BuiltinLclApplicationId, BuiltinLclFormId,
    BuiltinFrameId, BuiltinDataModuleId, BuiltinInheritedFormId,
    BuiltinDialogId, BuiltinLclFrameId);
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Index: Integer;
  Names: TTyBuiltinNames;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
begin
  Catalog := NewCatalog;
  try
    AssertEquals('every builtin registers', Length(Ids), Catalog.Count);
    Names := Default(TTyBuiltinNames);
    Names.UnitName := 'unit7';
    Names.FormName := 'Form7';
    Names.FrameName := 'Frame7';
    Names.DialogName := 'Dialog7';
    Names.DataModuleName := 'DataModule7';
    AssertFalse('nothing to inherit from yet',
      Catalog.FindById(BuiltinInheritedFormId).IsAvailable);
    SetLength(Names.Ancestors, 1);
    Names.Ancestors[0] := 'unit1.TForm1';
    SuggestBuiltinNames(Catalog, Names);
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      for Index := 0 to High(Ids) do
      begin
        AssertTrue('template selects: ' + Ids[Index],
          Flow.SelectTemplate(Ids[Index], Error));
        Plan := Flow.BuildPlan(Error);
        try
          AssertTrue('template builds with defaults: ' +
            Ids[Index] + ': ' + Error, Plan <> nil);
          AssertTrue('template validates clean: ' + Ids[Index],
            PlanIsClean(Plan, TargetDir));
        finally
          Plan.Free;
        end;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.UnitWithTestAddsSemanticallyRelatedItems;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
  Result: TTyCreationResult;
  TestContent: string;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the pair template selects',
        Flow.SelectTemplate(BuiltinUnitWithTestId, Error));
      AssertTrue('the unit name accepts',
        Flow.SetInput('UnitName', 'MyUnit', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the pair plan builds: ' + Error, Plan <> nil);
        AssertEquals('the pair carries two files', 2, Plan.FileCount);
        AssertEquals('the pair carries two graph edits', 2,
          Plan.GraphEditCount);
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertTrue('the pair commit succeeds: ' + Result.Error,
          Result.Success);
        AssertEquals('both graph edits apply through the seam', 2,
          Result.GraphApplied);
        AssertEquals('the memory target holds both units', 2,
          Graph.UnitCount);
        AssertTrue('the unit lands on disk',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'MyUnit.pas'));
        AssertTrue('the test lands on disk',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'test_MyUnit.pas'));
        TestContent := string(ReadTestFile(
          IncludeTrailingPathDelimiter(TargetDir) +
          'test_MyUnit.pas'));
        AssertTrue('the test references its unit',
          Pos('MyUnit', TestContent) > 0);
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.VisualTemplatesAreLiveInThisRow;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Manifest: TTyTemplateManifest;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
begin
  Catalog := NewCatalog;
  try
    Manifest := Catalog.FindById(BuiltinVisualApplicationId);
    AssertTrue('the visual application resolves in the catalog',
      Manifest <> nil);
    AssertTrue('the visual application is available',
      Manifest.IsAvailable);
    AssertTrue('no application refusal remains',
      Manifest.UnavailableReason = '');
    Manifest := Catalog.FindById(BuiltinVisualFormId);
    AssertTrue('the visual form resolves in the catalog',
      Manifest <> nil);
    AssertTrue('the visual form is available',
      Manifest.IsAvailable);
    AssertTrue('no form refusal remains',
      Manifest.UnavailableReason = '');
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the visual application selects',
        Flow.SelectTemplate(BuiltinVisualApplicationId, Error));
      AssertTrue('the visual form selects',
        Flow.SelectTemplate(BuiltinVisualFormId, Error));
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.PostActionOpensNothingBeforeCommitSucceeds;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Evil: TTyGenerationPlan;
  Plan: TTyGenerationPlan;
  Raised: Boolean;
  Result: TTyCreationResult;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the console selects',
        Flow.SelectTemplate(BuiltinConsoleId, Error));
      AssertTrue('the name accepts',
        Flow.SetInput('ProjectName', 'MyConsole', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the plan builds', Plan <> nil);
        AssertEquals('building opens nothing', 0,
          Opener.Opened.Count);
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertTrue('the commit succeeds', Result.Success);
        AssertEquals('one document opens after success', 1,
          Opener.Opened.Count);
      finally
        Plan.Free;
      end;
      Evil := TTyGenerationPlan.Create('builtin.console', '1.0',
        TemplateSourceBuiltin);
      try
        Evil.AddTextFile('..' + PathDelim + 'escape.pas',
          PlanTextEncodingUtf8, PlanLineEndingCrlf,
          'unit escape; interface implementation end.'#13#10);
        Evil.Resolve;
        Raised := False;
        try
          Flow.CommitPlan(Evil, StagingDir, TargetDir, nil);
        except
          on E: ETyPlanError do
            Raised := True;
        end;
        AssertTrue('an invalid commit refuses', Raised);
        AssertEquals('a failed commit opens nothing', 1,
          Opener.Opened.Count);
      finally
        Evil.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.BuiltinGraphEditsRouteThroughTheSeam;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Index: Integer;
  Journal: TStringList;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
  Result: TTyCreationResult;
  FoundFailure: Boolean;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the console selects',
        Flow.SelectTemplate(BuiltinConsoleId, Error));
      AssertTrue('the name accepts',
        Flow.SetInput('ProjectName', 'MyConsole', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the plan builds', Plan <> nil);
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertTrue('the commit succeeds: ' + Result.Error,
          Result.Success);
        AssertEquals('the seam applies one graph edit', 1,
          Result.GraphApplied);
        AssertEquals('no graph edit stays pending', 0,
          Result.GraphPending);
        AssertEquals('the memory target holds the unit', 1,
          Graph.UnitCount);
        AssertEquals('the applied unit names its file',
          'mainunit.pas', Graph.UnitPath(0));
        AssertTrue('the file target holds the plan files',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'MyConsole.lpr'));
        Journal := TStringList.Create;
        try
          Journal.LoadFromFile(Result.JournalPath);
          FoundFailure := False;
          for Index := 0 to Journal.Count - 1 do
            if Pos('"status":"failed"', Journal[Index]) > 0 then
              FoundFailure := True;
          AssertFalse('a clean commit journals no failure',
            FoundFailure);
        finally
          Journal.Free;
        end;
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.NilTargetLeavesEditsPending;
var
  Applier: TTyBuiltinGraphApplier;
  Applied: TTyGraphApplyResult;
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the pair selects',
        Flow.SelectTemplate(BuiltinUnitWithTestId, Error));
      AssertTrue('the name accepts',
        Flow.SetInput('UnitName', 'MyUnit', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the plan builds', Plan <> nil);
        Applier := TTyBuiltinGraphApplier.Create;
        try
          Applied := Applier.Apply(Plan, nil);
        finally
          Applier.Free;
        end;
        AssertTrue('a nil target still succeeds', Applied.Success);
        AssertEquals('nothing applies without a target', 0,
          Applied.AppliedGraphEdits);
        AssertEquals('both edits stay pending', 2,
          Applied.PendingGraphEdits);
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.PostActionPolicyPinsPresentationOnlyVersusAuthorized;
begin
  AssertTrue('opening a document is presentation-only',
    TTyBuiltinPostActionPolicy.Decide(PostActionOpenDocument,
    'main.pas') = padPresentationOnly);
  AssertTrue('opening a designer is presentation-only',
    TTyBuiltinPostActionPolicy.Decide(PostActionOpenDesigner,
    'main.pas') = padPresentationOnly);
  AssertTrue('showing documentation is presentation-only',
    TTyBuiltinPostActionPolicy.Decide(PostActionShowDocumentation,
    'readme.md') = padPresentationOnly);
  AssertTrue('installing a package needs authorization',
    TTyBuiltinPostActionPolicy.Decide(PostActionInstallPackage,
    'MyPackage') = padRequiresAuthorization);
  AssertTrue('restoring dependencies needs authorization',
    TTyBuiltinPostActionPolicy.Decide(PostActionRestoreDependencies,
    '') = padRequiresAuthorization);
  AssertTrue('running a task needs authorization',
    TTyBuiltinPostActionPolicy.Decide(PostActionRunTask,
    'build') = padRequiresAuthorization);
  AssertTrue('building a project needs authorization',
    TTyBuiltinPostActionPolicy.Decide(PostActionBuildProject,
    'MyConsole') = padRequiresAuthorization);
  AssertTrue('an unknown kind refuses',
    TTyBuiltinPostActionPolicy.Decide('LaunchRocket',
    'main.pas') = padRefused);
  AssertTrue('an initializer label refuses',
    TTyBuiltinPostActionPolicy.Decide('Initialize',
    'setup.sh') = padRefused);
end;

procedure TBuiltinTemplatesTests.ScriptCarryingActionsRequireAuthorizationOrRefuse;
var
  Catalog: TTyTemplateCatalog;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
  Result: TTyCreationResult;
begin
  AssertTrue('a shell script is a script target',
    TTyBuiltinPostActionPolicy.IsScriptTarget('setup.sh'));
  AssertTrue('a powershell script is a script target',
    TTyBuiltinPostActionPolicy.IsScriptTarget('setup.ps1'));
  AssertFalse('a pascal unit is not a script target',
    TTyBuiltinPostActionPolicy.IsScriptTarget('main.pas'));
  AssertTrue('opening a script needs authorization',
    TTyBuiltinPostActionPolicy.Decide(PostActionOpenDocument,
    'setup.sh') = padRequiresAuthorization);
  AssertTrue('running a script needs authorization',
    TTyBuiltinPostActionPolicy.Decide(PostActionRunTask,
    'setup.sh') = padRequiresAuthorization);
  AssertTrue('an unknown kind on a script refuses',
    TTyBuiltinPostActionPolicy.Decide('BlendCoffee',
    'setup.sh') = padRefused);
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      Plan := TTyGenerationPlan.Create('builtin.console', '1.0',
        TemplateSourceBuiltin);
      try
        Plan.AddTextFile('main.pas', PlanTextEncodingUtf8,
          PlanLineEndingCrlf,
          'unit main; interface implementation end.'#13#10);
        Plan.AddPostAction(PostActionRunTask, 'setup.sh');
        Plan.Resolve;
        AssertTrue('the script plan validates',
          PlanIsClean(Plan, TargetDir));
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertTrue('the file commit succeeds', Result.Success);
        AssertEquals('an authorized action opens nothing', 0,
          Result.OpenedDocuments);
        AssertEquals('one action waits for authorization', 1,
          Result.AuthorizationPending);
        AssertEquals('the opener stays silent', 0,
          Opener.Opened.Count);
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.FlowFollowsSelectSearchInputPreviewCommitOrder;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
  Preview: TStringList;
  Result: TTyCreationResult;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertFalse('setting an input before selection refuses',
        Flow.SetInput('ProjectName', 'MyConsole', Error));
      AssertTrue('the refusal names the missing selection',
        Pos('No template selected', Error) > 0);
      Plan := Flow.BuildPlan(Error);
      AssertTrue('building before selection returns nothing',
        Plan = nil);
      AssertTrue('the build refusal names the missing selection',
        Pos('No template selected', Error) > 0);
      AssertTrue('selection follows search',
        Length(Flow.SearchTemplates('console')) > 0);
      AssertTrue('the console selects',
        Flow.SelectTemplate(BuiltinConsoleId, Error));
      AssertTrue('the name accepts',
        Flow.SetInput('ProjectName', 'MyConsole', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the plan builds', Plan <> nil);
        Preview := Flow.PreviewPlan(Plan);
        try
          AssertTrue('preview follows inputs',
            Pos('MyConsole', Preview.Text) > 0);
        finally
          Preview.Free;
        end;
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertTrue('commit follows preview', Result.Success);
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.TypedInputsKeepTheirKindsThroughPlanning;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the console selects',
        Flow.SelectTemplate(BuiltinConsoleId, Error));
      AssertTrue('the project name accepts',
        Flow.SetInput('ProjectName', 'MyConsole', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the console plan builds', Plan <> nil);
        AssertTrue('the project name keeps its kind',
          Plan.Parameters[0].InputKind = tikPascalIdentifier);
      finally
        Plan.Free;
      end;
      AssertTrue('the unit selects',
        Flow.SelectTemplate(BuiltinUnitId, Error));
      AssertFalse('a leading digit is not a class name',
        Flow.SetInput('ClassName', '1Bad', Error));
      AssertTrue('the refusal names the class rule',
        Pos('valid Pascal class name', Error) > 0);
      AssertTrue('the unit name accepts',
        Flow.SetInput('UnitName', 'MyUnit', Error));
      AssertTrue('the class name accepts',
        Flow.SetInput('ClassName', 'TMyClass', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the unit plan builds', Plan <> nil);
        AssertEquals('the unit plan carries two inputs', 2,
          Plan.ParameterCount);
        AssertTrue('the unit name keeps its kind',
          Plan.Parameters[0].InputKind = tikUnitName);
        AssertTrue('the class name keeps its kind',
          Plan.Parameters[1].InputKind = tikClassName);
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.SearchFindsAssetsByNameAndId;
var
  Catalog: TTyTemplateCatalog;
  Found: TTyTemplateManifestArray;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Flow: TTyCreationFlow;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      Found := Flow.SearchTemplates('console');
      AssertTrue('search finds the console project',
        Length(Found) >= 1);
      Found := Flow.SearchTemplates('builtin.unit');
      AssertTrue('search finds the unit by stable id',
        Length(Found) >= 1);
      Found := Flow.SearchTemplates('');
      AssertEquals('an empty query lists every asset', Catalog.Count,
        Length(Found));
      Found := Flow.SearchTemplates('no-such-template-xyz');
      AssertEquals('an unknown query finds nothing', 0,
        Length(Found));
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.GraphApplyFailureRestoresFilesAndJournalsRollback;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Failing: TFailingGraphTarget;
  FailingIntf: ITyGraphApplyTarget;
  FoundGraphFailure: Boolean;
  Index: Integer;
  Journal: TStringList;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
  Result: TTyCreationResult;
  RolledBack: Integer;
begin
  Catalog := NewCatalog;
  try
    Failing := TFailingGraphTarget.Create;
    Failing.FailRelPath := 'mainunit.pas';
    FailingIntf := Failing;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, FailingIntf, OpenerIntf);
    try
      AssertTrue('the console selects',
        Flow.SelectTemplate(BuiltinConsoleId, Error));
      AssertTrue('the name accepts',
        Flow.SetInput('ProjectName', 'MyConsole', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the plan builds', Plan <> nil);
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertFalse('a failing graph fails the commit',
          Result.Success);
        AssertTrue('the failure names the graph step',
          (Pos('mainunit.pas', Result.Error) > 0) and
          (Pos('graph', Result.Error) > 0));
        AssertFalse('the program is gone',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'MyConsole.lpr'));
        AssertFalse('the unit is gone',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'mainunit.pas'));
        AssertFalse('the readme is gone',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'readme.md'));
        AssertEquals('all four file steps roll back', 4,
          Result.StepsRolledBack);
        AssertEquals('nothing applies through the failing seam', 0,
          Result.GraphApplied);
        AssertEquals('the opener stays silent', 0,
          Opener.Opened.Count);
        Journal := TStringList.Create;
        try
          Journal.LoadFromFile(Result.JournalPath);
          RolledBack := 0;
          FoundGraphFailure := False;
          for Index := 0 to Journal.Count - 1 do
          begin
            if Pos('"status":"rolledback"', Journal[Index]) > 0 then
              Inc(RolledBack);
            if (Pos('"op":"graph', Journal[Index]) > 0) and
              (Pos('"status":"failed"', Journal[Index]) > 0) then
              FoundGraphFailure := True;
          end;
          AssertEquals('the journal shows every rollback', 4,
            RolledBack);
          AssertTrue('the journal names the graph failure',
            FoundGraphFailure);
        finally
          Journal.Free;
        end;
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.RefusedPostActionsOpenNothingAndAreNotPending;
var
  Catalog: TTyTemplateCatalog;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
  Result: TTyCreationResult;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      Plan := TTyGenerationPlan.Create('builtin.console', '1.0',
        TemplateSourceBuiltin);
      try
        Plan.AddTextFile('main.pas', PlanTextEncodingUtf8,
          PlanLineEndingCrlf,
          'unit main; interface implementation end.'#13#10);
        Plan.AddPostAction('Initialize', 'setup.sh');
        Plan.Resolve;
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertFalse('an initializer post action refuses',
          Result.Success);
        AssertEquals('the refusal counts once', 1,
          Result.RefusedPostActions);
        AssertEquals('a refusal is never pending', 0,
          Result.AuthorizationPending);
        AssertEquals('a refusal opens nothing', 0,
          Result.OpenedDocuments);
        AssertTrue('the refusal names the action',
          Pos('Initialize', Result.Error) > 0);
        AssertEquals('the opener stays silent', 0,
          Opener.Opened.Count);
        AssertFalse('a refusal writes no files',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'main.pas'));
      finally
        Plan.Free;
      end;
      Plan := TTyGenerationPlan.Create('builtin.console', '1.0',
        TemplateSourceBuiltin);
      try
        Plan.AddTextFile('main.pas', PlanTextEncodingUtf8,
          PlanLineEndingCrlf,
          'unit main; interface implementation end.'#13#10);
        Plan.AddPostAction('BlendCoffee', 'main.pas');
        Plan.Resolve;
        Result := Flow.CommitPlan(Plan, StagingDir, TargetDir, nil);
        AssertFalse('an unknown post action refuses',
          Result.Success);
        AssertEquals('the unknown refusal counts once', 1,
          Result.RefusedPostActions);
        AssertEquals('an unknown refusal is never pending', 0,
          Result.AuthorizationPending);
        AssertEquals('an unknown refusal opens nothing', 0,
          Result.OpenedDocuments);
        AssertTrue('the unknown refusal names the action',
          Pos('BlendCoffee', Result.Error) > 0);
        AssertEquals('the opener stays silent', 0,
          Opener.Opened.Count);
        AssertFalse('an unknown refusal writes no files',
          FileExists(IncludeTrailingPathDelimiter(TargetDir) +
          'main.pas'));
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.BuiltinDependenciesAreVersionless;
var
  Catalog: TTyTemplateCatalog;
  Emitted: string;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;

  function EmittedOutput(const APlan: TTyGenerationPlan): string;
  var
    Slot: Integer;
    Text: TStringList;
  begin
    Result := '';
    for Slot := 0 to APlan.FileCount - 1 do
      Result := Result + string(APlan.Files[Slot].Content);
    for Slot := 0 to APlan.DependencyCount - 1 do
      Result := Result + APlan.Dependencies[Slot].PackageId +
        APlan.Dependencies[Slot].Version;
    for Slot := 0 to APlan.PostActionCount - 1 do
      Result := Result + APlan.PostActions[Slot].Kind +
        APlan.PostActions[Slot].Target;
    Text := APlan.Preview;
    try
      Result := Result + Text.Text;
    finally
      Text.Free;
    end;
  end;

begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the package selects',
        Flow.SelectTemplate(BuiltinPackageId, Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the package plan builds', Plan <> nil);
        AssertEquals('the package carries one dependency', 1,
          Plan.DependencyCount);
        AssertEquals('the package depends on FCL', 'FCL',
          Plan.Dependencies[0].PackageId);
        AssertEquals('the package dependency is versionless', '',
          Plan.Dependencies[0].Version);
        Emitted := EmittedOutput(Plan);
        AssertTrue('no version literal survives in package output',
          Pos('3.2.2', Emitted) = 0);
      finally
        Plan.Free;
      end;
      AssertTrue('the test project selects',
        Flow.SelectTemplate(BuiltinTestProjectId, Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the test plan builds', Plan <> nil);
        AssertEquals('the test plan carries one dependency', 1,
          Plan.DependencyCount);
        AssertEquals('the test plan depends on what has FPCUnit', 'FCL',
          Plan.Dependencies[0].PackageId);
        AssertEquals('the test dependency is versionless', '',
          Plan.Dependencies[0].Version);
        Emitted := EmittedOutput(Plan);
        AssertTrue('no version literal survives in test output',
          Pos('3.2.2', Emitted) = 0);
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.TyControlsApplicationValidatesClean;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  FoundDependency: Boolean;
  FoundLfm: Boolean;
  FoundLpi: Boolean;
  FoundLpr: Boolean;
  FoundPas: Boolean;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Index: Integer;
  LfmText: string;
  LpiText: string;
  LprText: string;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  PasText: string;
  Plan: TTyGenerationPlan;
  Rel: string;
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the TyControls application selects',
        Flow.SelectTemplate(BuiltinVisualApplicationId, Error));
      AssertTrue('the project name accepts',
        Flow.SetInput('ProjectName', 'MyApp', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the TyControls plan builds: ' + Error,
          Plan <> nil);
        AssertTrue('the TyControls plan validates clean',
          PlanIsClean(Plan, TargetDir));
        FoundDependency := False;
        for Index := 0 to Plan.DependencyCount - 1 do
          if SameText(Plan.Dependencies[Index].PackageId,
            'tycontrols') then
            FoundDependency := True;
        AssertTrue('the TyControls plan carries tycontrols',
          FoundDependency);
        FoundLpi := False;
        FoundLpr := False;
        FoundPas := False;
        FoundLfm := False;
        LpiText := '';
        LprText := '';
        PasText := '';
        LfmText := '';
        for Index := 0 to Plan.FileCount - 1 do
        begin
          Rel := LowerCase(Plan.Files[Index].RelPath);
          if Rel = LowerCase('MyApp.lpi') then
          begin
            FoundLpi := True;
            LpiText := string(Plan.Files[Index].Content);
          end;
          if Rel = LowerCase('MyApp.lpr') then
          begin
            FoundLpr := True;
            LprText := string(Plan.Files[Index].Content);
          end;
          if Rel = 'unit1.pas' then
          begin
            FoundPas := True;
            PasText := string(Plan.Files[Index].Content);
          end;
          if Rel = 'unit1.lfm' then
          begin
            FoundLfm := True;
            LfmText := string(Plan.Files[Index].Content);
          end;
        end;
        AssertTrue('the plan carries MyApp.lpi', FoundLpi);
        AssertTrue('the plan carries MyApp.lpr', FoundLpr);
        AssertTrue('the plan carries unit1.pas', FoundPas);
        AssertTrue('the plan carries unit1.lfm', FoundLfm);
        AssertTrue('the lpi names tycontrols',
          Pos('tycontrols', LowerCase(LpiText)) > 0);
        AssertTrue('the lpr names the project',
          Pos('MyApp', LprText) > 0);
        AssertTrue('the pas names TTyForm',
          Pos('TTyForm', PasText) > 0);
        AssertTrue('the pas uses tyControls.Form',
          Pos('tyControls.Form', PasText) > 0);
        AssertTrue('the unit gives the form a class of its own',
          Pos('TForm1 = class(TTyForm)', PasText) > 0);
        AssertTrue('and the lfm is of that class',
          Pos('object Form1: TForm1', LfmText) = 1);
        for Index := 0 to Plan.FileCount - 1 do
        begin
          Rel := LowerCase(Plan.Files[Index].RelPath);
          AssertTrue('state lives under .tyfpcode sidecars only: ' +
            Plan.Files[Index].RelPath,
            (ExtractFileExt(Rel) = '.lpi') or
            (ExtractFileExt(Rel) = '.lpr') or
            (ExtractFileExt(Rel) = '.pas') or
            (ExtractFileExt(Rel) = '.lfm') or
            (Rel = 'myapp.ico') or (Rel = '.gitignore') or
            (Pos('.tyfpcode/', Rel) = 1) or
            (Pos('.tyfpcode\', Rel) = 1));
        end;
      finally
        Plan.Free;
      end;
      AssertTrue('the form item selects',
        Flow.SelectTemplate(BuiltinVisualFormId, Error));
      AssertTrue('the unit name accepts',
        Flow.SetInput('UnitName', 'MyForm', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the form plan builds: ' + Error, Plan <> nil);
        AssertTrue('the form plan validates clean',
          PlanIsClean(Plan, TargetDir));
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.GeneratedFormLfmLoadsInTask4Host;
var
  Catalog: TTyTemplateCatalog;
  Host: TTyDesignerHarness;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Index: Integer;
  LfmText: string;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
  Plan: TTyGenerationPlan;
  UnitText: string = '';
begin
  Catalog := NewCatalog;
  try
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertTrue('the TyControls application selects',
        Flow.SelectTemplate(BuiltinVisualApplicationId, Error));
      AssertTrue('the project name accepts',
        Flow.SetInput('ProjectName', 'MyApp', Error));
      Plan := Flow.BuildPlan(Error);
      try
        AssertTrue('the TyControls plan builds: ' + Error,
          Plan <> nil);
        LfmText := '';
        for Index := 0 to Plan.FileCount - 1 do
          if LowerCase(Plan.Files[Index].RelPath) = 'unit1.lfm' then
            LfmText := string(Plan.Files[Index].Content)
          else if LowerCase(Plan.Files[Index].RelPath) = 'unit1.pas' then
            UnitText := string(Plan.Files[Index].Content);
        AssertTrue('the plan carries unit1.lfm', LfmText <> '');
        Host := TTyDesignerHarness.Create;
        try
          AssertTrue('the designer host starts', Host.Start);
          AssertTrue('the generated lfm loads in the Host: ' +
            Host.Reason, Host.Open(LfmText, 'unit1.lfm', UnitText));
          AssertEquals('the generated root has its own class', 'TForm1',
            Host.Scene.RootClass);
          AssertEquals('the generated root keeps its name', 'Form1',
            Host.Scene.RootName);
        finally
          Host.Free;
        end;
      finally
        Plan.Free;
      end;
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.EveryDesignedItemLoadsInTheHost;
const
  Ids: array[0..7] of string = (BuiltinVisualFormId, BuiltinLclFormId,
    BuiltinFrameId, BuiltinDataModuleId, BuiltinInheritedFormId,
    BuiltinLclApplicationId, BuiltinDialogId, BuiltinLclFrameId);
  Ancestors: array[0..7] of string = ('TTyForm', 'TForm', 'TTyFrame',
    'TDataModule', 'TForm1', 'TForm', 'TTyDialog', 'TFrame');
var
  Catalog: TTyTemplateCatalog;
  Error, FormText, UnitText: string;
  Flow: TTyCreationFlow;
  Host: TTyDesignerHarness;
  Index, Place: Integer;
  Names: TTyBuiltinNames;
  Plan: TTyGenerationPlan;
begin
  ForceDirectories(TargetDir);
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'unit1.lfm',
    'object Form1: TForm1'#10'  Width = 300'#10'end'#10);
  WriteTestFile(IncludeTrailingPathDelimiter(TargetDir) + 'unit1.pas',
    'unit unit1;'#10'interface'#10'uses Forms;'#10'type'#10 +
    '  TForm1 = class(TForm)'#10'  end;'#10'implementation'#10'end.'#10);
  Names := Default(TTyBuiltinNames);
  Names.UnitName := 'unit7';
  Names.FormName := 'View7';
  Names.FrameName := 'View7';
  Names.DialogName := 'View7';
  Names.DataModuleName := 'View7';
  SetLength(Names.Ancestors, 1);
  Names.Ancestors[0] := 'unit1.TForm1';
  Host := TTyDesignerHarness.Create;
  Catalog := NewCatalog;
  Flow := TTyCreationFlow.Create(Catalog, nil, nil);
  try
    SuggestBuiltinNames(Catalog, Names);
    AssertTrue('the designer host starts', Host.Start);
    for Index := 0 to High(Ids) do
    begin
      AssertTrue(Flow.SelectTemplate(Ids[Index], Error));
      Plan := Flow.BuildPlan(Error);
      try
        for Place := 0 to Plan.FileCount - 1 do
          if ExtractFileExt(Plan.Files[Place].RelPath) = '.lfm' then
            FormText := Plan.Files[Place].Content
          else if ExtractFileExt(Plan.Files[Place].RelPath) = '.pas' then
            UnitText := Plan.Files[Place].Content;
      finally
        Plan.Free;
      end;
      AssertTrue(Ids[Index] + ' names its ancestor', Pos('= class(' +
        Ancestors[Index] + ')', UnitText) > 0);
      AssertTrue(Ids[Index] + ' opens: ' + Host.Reason, Host.Open(FormText,
        IncludeTrailingPathDelimiter(TargetDir) + 'unit7.lfm', UnitText,
        IncludeTrailingPathDelimiter(TargetDir)));
      AssertTrue(Ids[Index] + ' can be changed: ' + Host.Reason,
        Host.CreateOn('TTimer', Host.Scene.RootName, 8, 8));
    end;
  finally
    Flow.Free;
    Catalog.Free;
    Host.Free;
  end;
end;

procedure TBuiltinTemplatesTests.TheTyControlsItemsAreTheOnesItRegisters;
var
  Catalog: TTyTemplateCatalog;
  Error, FormText, ProgramText, UnitText: string;
  Flow: TTyCreationFlow;
  Names: TTyBuiltinNames;

  procedure Take(const ATemplateId: string);
  var
    Place: Integer;
    Plan: TTyGenerationPlan;
  begin
    ProgramText := '';
    AssertTrue(Flow.SelectTemplate(ATemplateId, Error));
    Plan := Flow.BuildPlan(Error);
    try
      for Place := 0 to Plan.FileCount - 1 do
        case ExtractFileExt(Plan.Files[Place].RelPath) of
          '.lfm': FormText := AdjustLineBreaks(Plan.Files[Place].Content);
          '.pas': UnitText := AdjustLineBreaks(Plan.Files[Place].Content);
          '.lpr': ProgramText := AdjustLineBreaks(Plan.Files[Place].Content);
        end;
    finally
      Plan.Free;
    end;
  end;

  procedure AssertHas(const AMessage, APart, AText: string);
  begin
    AssertTrue(AMessage + ':'#10 + AText, Pos(AdjustLineBreaks(APart),
      AText) > 0);
  end;

begin
  Names := Default(TTyBuiltinNames);
  Names.UnitName := 'unit7';
  Names.FormName := 'Form7';
  Names.FrameName := 'Frame7';
  Names.DialogName := 'Dialog7';
  Catalog := NewCatalog;
  Flow := TTyCreationFlow.Create(Catalog, nil, nil);
  try
    SuggestBuiltinNames(Catalog, Names);
    Take(BuiltinVisualApplicationId);
    AssertEquals('the main form has its title bar and style controller',
      StringReplace(TyFormTemplateLfm('Form1', True), 'Caption = ''Form1''',
      'Caption = ''MyApp''', []), FormText);
    AssertHas('its class declares both', 'TForm1 = class(TTyForm)'#10 +
      TyFormTemplateFields(True) + '  private'#10, UnitText);
    AssertHas('and uses their units', 'tyControls.Form, tyControls.Controller',
      UnitText);
    AssertHas('the program registers the themes before its forms',
      '  TyRegisterBuiltinThemes;'#10 +
      '  Application.CreateForm(TForm1, Form1);'#10, ProgramText);
    AssertHas('has the unit they are in', 'tyControls.BuiltinThemes',
      ProgramText);
    AssertHas('and the main window on the taskbar',
      '  Application.MainFormOnTaskbar := True;'#10, ProgramText);
    Take(BuiltinVisualFormId);
    AssertEquals('another form has its title bar',
      TyFormTemplateLfm('Form7', False), FormText);
    AssertHas('and declares it', 'TForm7 = class(TTyForm)'#10 +
      TyFormTemplateFields(False) + '  private'#10, UnitText);
    Take(BuiltinDialogId);
    AssertEquals('a dialog brings its own title bar',
      AdjustLineBreaks('object Dialog7: TDialog7'#10'  Left = 300'#10 +
      '  Height = 320'#10'  Top = 200'#10'  Width = 480'#10 +
      '  BorderIcons = [biSystemMenu]'#10'  Caption = ''Dialog7'''#10 +
      'end'#10), FormText);
    AssertHas('and descends from TTyDialog', 'TDialog7 = class(TTyDialog)',
      UnitText);
    AssertHas('in its unit', 'tyControls.Dialogs', UnitText);
    Take(BuiltinFrameId);
    AssertHas('a frame descends from TTyFrame', 'TFrame7 = class(TTyFrame)',
      UnitText);
    AssertHas('in its unit', 'tyControls.Frame', UnitText);
    AssertEquals('and has no variable, for whoever places it owns it', 0,
      Pos('Frame7: TFrame7', UnitText));
  finally
    Flow.Free;
    Catalog.Free;
  end;
end;

procedure TBuiltinTemplatesTests.NonTyControlsVisualStillRefusesNamingTheHost;
var
  Catalog: TTyTemplateCatalog;
  Error: string;
  Flow: TTyCreationFlow;
  Graph: TTyMemoryGraphTarget;
  GraphIntf: ITyGraphApplyTarget;
  Manifest: TTyTemplateManifest;
  Opener: TRecordingOpener;
  OpenerIntf: ITyCreatedDocumentOpener;
begin
  AssertTrue('the Host refusal names the Designer Host',
    Pos('Designer Host', BuiltinDesignerHostRefusal) > 0);
  Catalog := NewCatalog;
  try
    Manifest := TTyTemplateManifest.Create('builtin.visual-future',
      'Future Visual', TemplateSourceBuiltin, BuiltinTemplateVersion,
      takProject);
    Manifest.SetDescription('Future visual variant.');
    Manifest.SetAuthor('TyFPCode');
    Manifest.SetLicense('MIT');
    Manifest.SetUnavailableReason(BuiltinDesignerHostRefusal);
    Catalog.Register(Manifest);
    Graph := TTyMemoryGraphTarget.Create;
    GraphIntf := Graph;
    Opener := TRecordingOpener.Create;
    OpenerIntf := Opener;
    Flow := TTyCreationFlow.Create(Catalog, GraphIntf, OpenerIntf);
    try
      AssertFalse('a non-TyControls visual still refuses',
        Flow.SelectTemplate('builtin.visual-future', Error));
      AssertTrue('the future refusal names the Designer Host',
        Pos('Designer Host', Error) > 0);
    finally
      Flow.Free;
    end;
  finally
    Catalog.Free;
  end;
end;

initialization
  RegisterTest(TBuiltinTemplatesTests);

end.
