unit test_mainform_commandcenter;

{$mode objfpc}{$H+}

interface

uses
  LCLType,
  Classes, SysUtils, Controls, Forms, fpcunit, testregistry,
  tyfpcode.core.settings, tyfpcode.doc.help, tyfpcode.doc.sources,
  tyfpcode.doc.symbolid, tyfpcode.lang.protocol, tyfpcode.mainform,
  tyfpcode.create.plan, tyfpcode.create.manifest, tyfpcode.doc.explorer,
  test_support;

type
  TMainFormCommandCenterTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function RowCount: Integer;
    function RowsText: string;
    function KindRows(const ACategory: string): Integer;
    function HasTitle(const ATitle: string): Boolean;
    function TemplateIdNamed(const ADisplayName: string): string;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheOverlayListsEveryShippedCommand;
    procedure TypedQueryFiltersToMatchingCommands;
    procedure InvokingStartCenterRunsItsButtonHandler;
    procedure DismissingLeavesDocumentsUntouched;
    procedure TheTitleButtonClosesAnOpenCommandCenter;
    procedure LeavingTheCommandCenterClosesIt;
    procedure EscapeFromAnywhereClosesTheCommandCenter;
    procedure WorkspaceFileFiltersToOneRow;
    procedure InvokingWorkspaceFileOpensTheDocument;
    procedure ProjectUnitFiltersThroughTheProject;
    procedure StagedSymbolFiltersToOneRow;
    procedure InvokingSymbolOpensTheDocumentAndDismisses;
    procedure EmptyOutlineListsNoSymbolRows;
    procedure StagedProjectFiltersToOneRow;
    procedure InvokingProjectOpensThroughTheProjectPathAndDismisses;
    procedure StagedPackageFiltersToOneRow;
    procedure EmptyGraphListsNoProjectOrPackageRows;
    procedure StagedTemplateFiltersToOneRow;
    procedure InvokingTemplateSelectsThroughTheTemplatePathAndDismisses;
    procedure StagedApiMemberFiltersToOneRow;
    procedure InvokingApiMemberOpensTheDocumentAndDismisses;
    procedure EmptyCatalogsListNoTemplateOrApiRows;
    procedure StagedWorkspaceSymbolFiltersToOneWorkspaceRow;
    procedure InvokingWorkspaceSymbolOpensTheDocumentAndDismisses;
    procedure UnitNameQueryMatchesWorkspaceRow;
    procedure EmptyExplorerListsNoWorkspaceRows;
    procedure OutlineResponseFeedsOneWorkspaceRow;
    procedure RefeedWithMovedLineKeepsOneWorkspaceRow;
    procedure PrefixFiltersOverlayToOneWorkspaceRow;
    procedure UnknownPrefixStillFindsOnOverlay;
    procedure StagedFormFiltersToOneRow;
    procedure InvokingFormSelectsThroughTheSelectionPathAndDismisses;
    procedure StagedComponentFiltersToOneRowByClassName;
    procedure InvokingComponentSelectsAndDismisses;
    procedure EmptyStructureListsNoFormOrComponentRows;
    procedure FpdocFiltersToOneLayoutRow;
    procedure InvokingLayoutSelectsThePageThroughTheTabPathAndDismisses;
    procedure MergeCaptionFiltersToOneLayoutRow;
    procedure EmptyQueryListsLayoutRows;
    procedure StagedRunFiltersToOneTestRow;
    procedure InvokingTestRevealsTheOutputPageAndDismisses;
    procedure StateQueryMatchesTestRowByResultState;
    procedure EmptyRunListShowsNoTestRows;
    procedure OpenedHelpFiltersToOneRow;
    procedure InvokingHelpRevealsTheHelpPageAndDismisses;
    procedure SourceIdQueryMatchesHelpRow;
    procedure NoOpenedHelpShowsNoHelpRows;
    procedure StagedSettingsFilterToOneSettingRow;
    procedure InvokingSettingOpensTheSettingsDocumentAndDismisses;
    procedure GroupQueryMatchesSettingRow;
    procedure EmptyQueryListsSettingRows;
  end;

implementation

procedure TMainFormCommandCenterTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormCommandCenterTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormCommandCenterTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FRoot := CreateTestDirectory('tyfpcode-commandcenter-');
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormCommandCenterTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
  StateDirectory: string;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  RestoreUserSettings;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the command center temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormCommandCenterTests.RowCount: Integer;
begin
  Result := Length(FForm.QuickPickTitlesForTest);
end;

function TMainFormCommandCenterTests.RowsText: string;
var
  Details: TStringArray;
  Index: Integer;
  Titles: TStringArray;
begin
  Titles := FForm.QuickPickTitlesForTest;
  Details := FForm.QuickPickDetailsForTest;
  Result := '';
  for Index := 0 to High(Titles) do
    Result := Result + Titles[Index] + ' | ' + Details[Index] + LineEnding;
end;

function TMainFormCommandCenterTests.KindRows(
  const ACategory: string): Integer;
var
  Details: TStringArray;
  Index: Integer;
begin
  Details := FForm.QuickPickDetailsForTest;
  Result := 0;
  for Index := 0 to High(Details) do
    if Pos(ACategory, Details[Index]) = 1 then
      Inc(Result);
end;

function TMainFormCommandCenterTests.HasTitle(const ATitle: string): Boolean;
var
  Index: Integer;
  Titles: TStringArray;
begin
  Titles := FForm.QuickPickTitlesForTest;
  for Index := 0 to High(Titles) do
    if Titles[Index] = ATitle then
      Exit(True);
  Result := False;
end;

function TMainFormCommandCenterTests.TemplateIdNamed(
  const ADisplayName: string): string;
var
  Index: Integer;
begin
  for Index := 0 to FForm.Controller.TemplateCatalog.Count - 1 do
    if FForm.Controller.TemplateCatalog.Manifests[Index].DisplayName =
      ADisplayName then
      Exit(FForm.Controller.TemplateCatalog.Manifests[Index].TemplateId);
  Fail('the catalog has no template named ' + ADisplayName);
  Result := '';
end;

procedure TMainFormCommandCenterTests.TheOverlayListsEveryShippedCommand;
begin
  FForm.OpenCommandCenter;
  AssertTrue('every shipped command lists', RowCount >= 12);
  AssertTrue('the overlay is visible', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.TypedQueryFiltersToMatchingCommands;
begin
  FForm.OpenCommandCenter;
  FForm.FilterCommandCenter('workbench.build');
  AssertEquals('the build command and the build context command match', 2,
    RowCount);
  AssertTrue('the build row survives', HasTitle('Build'));
  AssertTrue('so does the build context row',
    HasTitle('Change Build Context...'));
end;

procedure TMainFormCommandCenterTests.InvokingStartCenterRunsItsButtonHandler;
var
  Host: TComponent;
begin
  Host := FindOwnedComponent(FForm, 'WelcomeFrame');
  AssertTrue('the welcome frame is a control', Host is TControl);
  AssertTrue('the start center is up at launch', TControl(Host).Visible);
  FForm.OpenCommandCenter;
  FForm.FilterCommandCenter('workbench.startcenter');
  AssertEquals('only the start center matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest('workbench.startcenter');
  AssertTrue('with nothing else open, Welcome stays', TControl(Host).Visible);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.DismissingLeavesDocumentsUntouched;
begin
  FForm.OpenCommandCenter;
  FForm.CloseCommandCenter;
  AssertFalse('the overlay dismisses', FForm.QuickPickShowing);
  AssertEquals('no document opened as a side effect', 0,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormCommandCenterTests.TheTitleButtonClosesAnOpenCommandCenter;
begin
  FForm.CommandCenterButton.Click;
  AssertTrue('the button opens it', FForm.QuickPickShowing);
  FForm.CommandCenterButton.Click;
  AssertFalse('and closes it again', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.LeavingTheCommandCenterClosesIt;
var
  Query: TComponent;
  Popup: TCustomForm;
begin
  FForm.OpenCommandCenter;
  AssertTrue('the overlay is open', FForm.QuickPickShowing);
  Query := FindOwnedComponent(FindOwnedComponent(FForm, 'QuickPickFrame'),
    'QueryEdit');
  AssertTrue('the overlay has a query', Query is TControl);
  Popup := GetParentForm(TControl(Query));
  AssertTrue('the overlay is a window of its own',
    Assigned(Popup) and (Popup <> FForm));
  Popup.Perform(CM_DEACTIVATE, 0, 0);
  AssertFalse('focus leaving its window closes it', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.EscapeFromAnywhereClosesTheCommandCenter;
var
  Key: Word;
begin
  FForm.OpenCommandCenter;
  Key := VK_ESCAPE;
  FForm.OnKeyDown(FForm, Key, []);
  AssertEquals('the form takes Escape', 0, Key);
  AssertFalse('and closes the command center', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.WorkspaceFileFiltersToOneRow;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) +
    'cmdcenter-file-probe.pas', 'program Probe;');
  AssertTrue('the workspace opens', FForm.Workspace.OpenFolder(FRoot));
  FForm.FilterCommandCenter('cmdcenter-file-probe');
  AssertEquals('only the workspace file matches', 1, RowCount);
  AssertTrue('the workspace file row survives',
    Pos('cmdcenter-file-probe', RowsText) > 0);
  AssertEquals('it is a workspace file', 1, KindRows('Workspace file'));
end;

procedure TMainFormCommandCenterTests.InvokingWorkspaceFileOpensTheDocument;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) +
    'cmdcenter-file-probe.pas', 'program Probe;');
  AssertTrue('the workspace opens', FForm.Workspace.OpenFolder(FRoot));
  FForm.FilterCommandCenter('cmdcenter-file-probe');
  AssertEquals('only the workspace file matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest(
    IncludeTrailingPathDelimiter(FForm.Workspace.Root) +
    'cmdcenter-file-probe.pas');
  AssertEquals('invoking opens the file as a document', 1,
    FForm.Controller.Documents.Count);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.ProjectUnitFiltersThroughTheProject;
var
  ProjectPath: string;
begin
  CopyTestFile(LpiFixturePath('build_modes.lpi'),
    IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'),
    IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'),
    IncludeTrailingPathDelimiter(FRoot) + 'helper.pas');
  ProjectPath := IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpi';
  AssertTrue('the corpus project must open',
    FForm.Controller.OpenProject(ProjectPath));
  FForm.FilterCommandCenter('helper.pas');
  AssertEquals('only the project unit matches', 1, RowCount);
  AssertTrue('the project file row survives', Pos('helper.pas', RowsText) > 0);
  AssertEquals('it is a project file', 1, KindRows('Project file'));
end;

function NewStagedOutlineItem(const AName, APath: string; ALine,
  AColumn: Integer): TTyLangItem;
begin
  Result := Default(TTyLangItem);
  Result.Text := AName;
  Result.Detail := '';
  Result.Path := APath;
  Result.Line := ALine;
  Result.Column := AColumn;
  Result.Depth := 0;
  Result.Length := 0;
end;

procedure TMainFormCommandCenterTests.StagedSymbolFiltersToOneRow;
var
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'sym_target.pas';
  WriteTestFile(TargetPath, 'unit sym_target;');
  AssertTrue('the symbol target opens',
    FForm.OpenDocument(TargetPath));
  SetLength(Staged, 1);
  Staged[0] := NewStagedOutlineItem('DoSaveProbe', TargetPath, 12, 1);
  FForm.Controller.SetOutlineForTest(TargetPath,
    FForm.Controller.Document.Version, Staged);
  FForm.FilterCommandCenter('dosaveprobe');
  AssertEquals('only the staged symbol matches', 1, RowCount);
  AssertTrue('the symbol row survives', HasTitle('DoSaveProbe'));
  AssertEquals('the symbol row names its line', 'Document symbol:12',
    FForm.QuickPickDetailsForTest[0]);
end;

procedure TMainFormCommandCenterTests.InvokingSymbolOpensTheDocumentAndDismisses;
var
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'sym_target.pas';
  WriteTestFile(TargetPath, 'unit sym_target;');
  SetLength(Staged, 1);
  Staged[0] := NewStagedOutlineItem('DoSaveProbe', TargetPath, 12, 1);
  FForm.Controller.SetOutlineForTest(TargetPath, 1, Staged);
  FForm.FilterCommandCenter('dosaveprobe');
  AssertEquals('only the staged symbol matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest(TargetPath);
  AssertEquals('invoking opens the file as a document', 1,
    FForm.Controller.Documents.Count);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.EmptyOutlineListsNoSymbolRows;
begin
  FForm.OpenCommandCenter;
  AssertEquals('no symbol rows without an outline', 0,
    KindRows('Document symbol'));
end;

procedure TMainFormCommandCenterTests.StagedProjectFiltersToOneRow;
var
  ProjectPath: string;
begin
  CopyTestFile(LpiFixturePath('build_modes.lpi'),
    IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'),
    IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'),
    IncludeTrailingPathDelimiter(FRoot) + 'helper.pas');
  ProjectPath := IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpi';
  AssertTrue('the corpus project must open',
    FForm.Controller.OpenProject(ProjectPath));
  FForm.FilterCommandCenter('build_modes.lpi');
  AssertEquals('only the staged project matches', 1, RowCount);
  AssertTrue('the project row survives', Pos('build_modes.lpi', RowsText) > 0);
  AssertEquals('it is a project', 1, KindRows('Project'));
end;

procedure TMainFormCommandCenterTests.InvokingProjectOpensThroughTheProjectPathAndDismisses;
var
  OpenedBefore: TObject;
  ProjectPath: string;
begin
  CopyTestFile(LpiFixturePath('build_modes.lpi'),
    IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'),
    IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'),
    IncludeTrailingPathDelimiter(FRoot) + 'helper.pas');
  ProjectPath := IncludeTrailingPathDelimiter(FRoot) + 'build_modes.lpi';
  AssertTrue('the corpus project must open',
    FForm.Controller.OpenProject(ProjectPath));
  OpenedBefore := FForm.Controller.Project;
  while FForm.Controller.Documents.Count > 0 do
    FForm.Controller.CloseDocument(0);
  FForm.FilterCommandCenter('build_modes.lpi');
  AssertEquals('only the staged project matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest(FForm.Controller.Graph.Projects[0].Path);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
  AssertNotNull('invoking opens through the project path',
    FForm.Controller.Project);
  AssertTrue('invoking re-opens through the project path, reusing the loaded project',
    TObject(FForm.Controller.Project) = OpenedBefore);
  AssertEquals('which is not loaded twice', 1,
    FForm.Controller.Graph.ProjectCount);
  AssertTrue('the opened project is the staged one',
    SameFileName(FForm.Controller.Project.Path, ProjectPath));
  AssertEquals('invoking a project opens its main unit and nothing else', 1,
    FForm.Controller.Documents.Count);
  AssertEquals('and the open document is that main unit', 'build_modes.lpr',
    ExtractFileName(FForm.Controller.Document.Path));
end;

procedure TMainFormCommandCenterTests.StagedPackageFiltersToOneRow;
begin
  AssertTrue('the package fixture must open',
    FForm.Controller.OpenPackage(LpkFixturePath('minimal.lpk')));
  FForm.FilterCommandCenter('minimal.lpk');
  AssertEquals('only the staged package matches', 1, RowCount);
  AssertTrue('the package row survives', Pos('minimal.lpk', RowsText) > 0);
  AssertEquals('it is a package', 1, KindRows('Package'));
end;

procedure TMainFormCommandCenterTests.EmptyGraphListsNoProjectOrPackageRows;
begin
  FForm.OpenCommandCenter;
  AssertEquals('no project rows without an open graph', 0,
    KindRows('Project'));
  AssertEquals('no package rows without an open graph', 0,
    KindRows('Package'));
end;

procedure TMainFormCommandCenterTests.StagedTemplateFiltersToOneRow;
begin
  FForm.FilterCommandCenter('console');
  AssertEquals('only the catalog template matches', 1, RowCount);
  AssertTrue('the template row survives', HasTitle('Console Project'));
  AssertEquals('it is a template', 1, KindRows('Template'));
end;

procedure TMainFormCommandCenterTests.InvokingTemplateSelectsThroughTheTemplatePathAndDismisses;
var
  Error: string;
  Plan: TTyGenerationPlan;
begin
  FForm.FilterCommandCenter('console');
  AssertEquals('only the catalog template matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest(TemplateIdNamed('Console Project'));
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
  Plan := FForm.Controller.BuildCreationPlan(Error);
  AssertNotNull('invoking selects through the template path', Plan);
  Plan.Free;
end;

procedure TMainFormCommandCenterTests.StagedApiMemberFiltersToOneRow;
var
  Found: TTyApiNodes;
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'api_target.pas';
  WriteTestFile(TargetPath, 'unit api_target;');
  SetLength(Staged, 2);
  Staged[0] := NewStagedOutlineItem('TApiProbe', TargetPath, 4, 5);
  Staged[0].Detail := 'Type(TObject)';
  Staged[1] := NewStagedOutlineItem('TApiProbe.WantedProbe', TargetPath, 10, 14);
  Staged[1].Detail := 'public procedure WantedProbe;';
  FForm.Controller.ExplorerAddPackage('pkg-apiprobe', '1.0.0', FRoot);
  FForm.Controller.ExplorerAddUnitOutline('pkg-apiprobe', 'api_target', TargetPath, Staged);
  Found := FForm.Controller.ExplorerSearch('wantedprobe');
  AssertEquals('the staged outline registers one member', 1, Length(Found));
  FForm.FilterCommandCenter('wantedprobe');
  AssertEquals('only the staged API member matches', 1,
    KindRows('API member'));
  AssertTrue('the API member row survives',
    HasTitle('TApiProbe.WantedProbe'));
end;

procedure TMainFormCommandCenterTests.InvokingApiMemberOpensTheDocumentAndDismisses;
var
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'api_target.pas';
  WriteTestFile(TargetPath, 'unit api_target;');
  SetLength(Staged, 2);
  Staged[0] := NewStagedOutlineItem('TApiProbe', TargetPath, 4, 5);
  Staged[0].Detail := 'Type(TObject)';
  Staged[1] := NewStagedOutlineItem('TApiProbe.WantedProbe', TargetPath, 10, 14);
  Staged[1].Detail := 'public procedure WantedProbe;';
  FForm.Controller.ExplorerAddPackage('pkg-apiprobe', '1.0.0', FRoot);
  FForm.Controller.ExplorerAddUnitOutline('pkg-apiprobe', 'api_target', TargetPath, Staged);
  FForm.FilterCommandCenter('wantedprobe');
  AssertEquals('only the staged API member matches', 1,
    KindRows('API member'));
  FForm.InvokeQuickPickItemForTest('TApiProbe.WantedProbe');
  AssertEquals('invoking opens the file as a document', 1,
    FForm.Controller.Documents.Count);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.EmptyCatalogsListNoTemplateOrApiRows;
begin
  FForm.Controller.TemplateCatalog.Clear;
  FForm.OpenCommandCenter;
  AssertEquals('no template rows without a registered catalog', 0,
    KindRows('Template'));
  AssertEquals('no API rows without staged members', 0,
    KindRows('API member'));
end;

procedure TMainFormCommandCenterTests.StagedWorkspaceSymbolFiltersToOneWorkspaceRow;
var
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'api_target.pas';
  WriteTestFile(TargetPath, 'unit api_target;');
  SetLength(Staged, 2);
  Staged[0] := NewStagedOutlineItem('TApiProbe', TargetPath, 4, 5);
  Staged[0].Detail := 'Type(TObject)';
  Staged[1] := NewStagedOutlineItem('TApiProbe.WantedProbe', TargetPath, 10, 14);
  Staged[1].Detail := 'public procedure WantedProbe;';
  FForm.Controller.ExplorerAddPackage('pkg-apiprobe', '1.0.0', FRoot);
  FForm.Controller.ExplorerAddUnitOutline('pkg-apiprobe', 'api_target', TargetPath, Staged);
  FForm.FilterCommandCenter('wantedprobe');
  AssertEquals('only the staged workspace symbol matches', 1,
    KindRows('Workspace symbol'));
  AssertTrue('the workspace row survives',
    HasTitle('TApiProbe.WantedProbe'));
end;

procedure TMainFormCommandCenterTests.InvokingWorkspaceSymbolOpensTheDocumentAndDismisses;
var
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'api_target.pas';
  WriteTestFile(TargetPath, 'unit api_target;');
  SetLength(Staged, 2);
  Staged[0] := NewStagedOutlineItem('TApiProbe', TargetPath, 4, 5);
  Staged[0].Detail := 'Type(TObject)';
  Staged[1] := NewStagedOutlineItem('TApiProbe.WantedProbe', TargetPath, 10, 14);
  Staged[1].Detail := 'public procedure WantedProbe;';
  FForm.Controller.ExplorerAddPackage('pkg-apiprobe', '1.0.0', FRoot);
  FForm.Controller.ExplorerAddUnitOutline('pkg-apiprobe', 'api_target', TargetPath, Staged);
  FForm.FilterCommandCenter('wantedprobe');
  AssertEquals('the workspace row is listed', 1,
    KindRows('Workspace symbol'));
  FForm.InvokeQuickPickItemForTest(TargetPath);
  AssertEquals('invoking opens the file as a document', 1,
    FForm.Controller.Documents.Count);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.UnitNameQueryMatchesWorkspaceRow;
var
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'api_target.pas';
  WriteTestFile(TargetPath, 'unit api_target;');
  SetLength(Staged, 2);
  Staged[0] := NewStagedOutlineItem('TApiProbe', TargetPath, 4, 5);
  Staged[0].Detail := 'Type(TObject)';
  Staged[1] := NewStagedOutlineItem('TApiProbe.WantedProbe', TargetPath, 10, 14);
  Staged[1].Detail := 'public procedure WantedProbe;';
  FForm.Controller.ExplorerAddPackage('pkg-apiprobe', '1.0.0', FRoot);
  FForm.Controller.ExplorerAddUnitOutline('pkg-apiprobe', 'api_target', TargetPath, Staged);
  FForm.FilterCommandCenter('api_target');
  AssertTrue('the workspace row survives a unit-name query',
    Pos('TApiProbe.WantedProbe | Workspace symbol', RowsText) > 0);
end;

procedure TMainFormCommandCenterTests.EmptyExplorerListsNoWorkspaceRows;
begin
  FForm.OpenCommandCenter;
  AssertEquals('no workspace rows without staged nodes', 0,
    KindRows('Workspace symbol'));
end;

procedure TMainFormCommandCenterTests.PrefixFiltersOverlayToOneWorkspaceRow;
var
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'api_target.pas';
  WriteTestFile(TargetPath, 'unit api_target;');
  SetLength(Staged, 2);
  Staged[0] := NewStagedOutlineItem('TApiProbe', TargetPath, 4, 5);
  Staged[0].Detail := 'Type(TObject)';
  Staged[1] := NewStagedOutlineItem('TApiProbe.WantedProbe', TargetPath, 10, 14);
  Staged[1].Detail := 'public procedure WantedProbe;';
  FForm.Controller.ExplorerAddPackage('pkg-apiprobe', '1.0.0', FRoot);
  FForm.Controller.ExplorerAddUnitOutline('pkg-apiprobe', 'api_target', TargetPath, Staged);
  FForm.FilterCommandCenter('ws:wantedprobe');
  AssertEquals('the prefix keeps one workspace row', 1,
    KindRows('Workspace symbol'));
  AssertEquals('the prefix keeps API rows out', 0, KindRows('API member'));
end;

procedure TMainFormCommandCenterTests.UnknownPrefixStillFindsOnOverlay;
var
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'api_target.pas';
  WriteTestFile(TargetPath, 'unit api_target;');
  SetLength(Staged, 2);
  Staged[0] := NewStagedOutlineItem('TApiProbe', TargetPath, 4, 5);
  Staged[0].Detail := 'Type(TObject)';
  Staged[1] := NewStagedOutlineItem('TApiProbe.WantedProbe', TargetPath, 10, 14);
  Staged[1].Detail := 'public procedure WantedProbe;';
  FForm.Controller.ExplorerAddPackage('pkg-apiprobe', '1.0.0', FRoot);
  FForm.Controller.ExplorerAddUnitOutline('pkg-apiprobe', 'api_target', TargetPath, Staged);
  FForm.FilterCommandCenter('zz:wantedprobe');
  AssertTrue('an unknown prefix still finds the row',
    Pos('TApiProbe.WantedProbe | Workspace symbol', RowsText) > 0);
end;

procedure TMainFormCommandCenterTests.OutlineResponseFeedsOneWorkspaceRow;
var
  Response: TTyLangResponse;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'fed_target.pas';
  WriteTestFile(TargetPath, 'unit fed_target;');
  AssertTrue('the feed target opens', FForm.OpenDocument(TargetPath));
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('TFedProbe', 'Type(TObject)', TargetPath, 4, 5, 0);
  Response.AddItem('TFedProbe.WantedProbe',
    'public procedure WantedProbe;', TargetPath, 10, 14, 1);
  FForm.Controller.SetOutlineForTest(TargetPath,
    FForm.Controller.Document.Version, nil);
  FForm.Controller.HandleLanguageResponse(nil, lrkOutline, Response);
  FForm.FilterCommandCenter('wantedprobe');
  AssertEquals('the fed outline answers one workspace row', 1,
    KindRows('Workspace symbol'));
end;

procedure TMainFormCommandCenterTests.RefeedWithMovedLineKeepsOneWorkspaceRow;
var
  Response: TTyLangResponse;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'fed_target.pas';
  WriteTestFile(TargetPath, 'unit fed_target;');
  AssertTrue('the feed target opens', FForm.OpenDocument(TargetPath));
  FForm.Controller.SetOutlineForTest(TargetPath,
    FForm.Controller.Document.Version, nil);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('TFedProbe', 'Type(TObject)', TargetPath, 4, 5, 0);
  Response.AddItem('TFedProbe.WantedProbe',
    'public procedure WantedProbe;', TargetPath, 10, 14, 1);
  FForm.Controller.HandleLanguageResponse(nil, lrkOutline, Response);
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('TFedProbe', 'Type(TObject)', TargetPath, 14, 5, 0);
  Response.AddItem('TFedProbe.WantedProbe',
    'public procedure WantedProbe;', TargetPath, 20, 14, 1);
  FForm.Controller.HandleLanguageResponse(nil, lrkOutline, Response);
  FForm.FilterCommandCenter('wantedprobe');
  AssertEquals('a moved member still answers once', 1,
    KindRows('Workspace symbol'));
  AssertTrue('the row carries the new line',
    Pos('Workspace symbol:20', RowsText) > 0);
end;

const
  CenterDesignerScenePayload =
    '{"children":[{"class":"TATButton","name":"SaveButton",' +
    '"caption":"Save"}]}';

procedure TMainFormCommandCenterTests.StagedFormFiltersToOneRow;
begin
  FForm.StageDesignerSceneForTest('MainForm', 'TTyForm',
    CenterDesignerScenePayload);
  FForm.FilterCommandCenter('mainform');
  AssertEquals('only the staged form matches', 1, RowCount);
  AssertTrue('the form row survives', HasTitle('MainForm'));
  AssertEquals('it is a form with its class', 1, KindRows('Form (TTyForm)'));
end;

procedure TMainFormCommandCenterTests.InvokingFormSelectsThroughTheSelectionPathAndDismisses;
begin
  FForm.StageDesignerSceneForTest('MainForm', 'TTyForm',
    CenterDesignerScenePayload);
  FForm.FilterCommandCenter('mainform');
  AssertEquals('only the staged form matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest('MainForm');
  AssertEquals('invoking selects through the selection path', 'MainForm',
    FForm.DesignerSelectedPrimary);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.StagedComponentFiltersToOneRowByClassName;
begin
  FForm.StageDesignerSceneForTest('MainForm', 'TTyForm',
    CenterDesignerScenePayload);
  FForm.FilterCommandCenter('tatbutton');
  AssertEquals('only the staged component matches', 1, RowCount);
  AssertTrue('the component row survives', HasTitle('SaveButton'));
  AssertEquals('it is a component with its class', 1,
    KindRows('Component (TATButton)'));
end;

procedure TMainFormCommandCenterTests.InvokingComponentSelectsAndDismisses;
begin
  FForm.StageDesignerSceneForTest('MainForm', 'TTyForm',
    CenterDesignerScenePayload);
  FForm.FilterCommandCenter('savebutton');
  AssertEquals('only the staged component matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest('SaveButton');
  AssertEquals('invoking selects through the selection path', 'SaveButton',
    FForm.DesignerSelectedPrimary);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.EmptyStructureListsNoFormOrComponentRows;
begin
  FForm.OpenCommandCenter;
  AssertEquals('no form rows without a staged scene', 0, KindRows('Form'));
  AssertEquals('no component rows without a staged scene', 0,
    KindRows('Component'));
end;

procedure TMainFormCommandCenterTests.FpdocFiltersToOneLayoutRow;
begin
  FForm.FilterCommandCenter('fpdoc');
  AssertEquals('only the fpdoc layout matches', 1, RowCount);
  AssertTrue('the layout row survives', HasTitle('Fpdoc'));
  AssertEquals('it is a layout', 1, KindRows('Layout'));
end;

procedure TMainFormCommandCenterTests.InvokingLayoutSelectsThePageThroughTheTabPathAndDismisses;
begin
  FForm.FilterCommandCenter('fpdoc');
  AssertEquals('only the fpdoc layout matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest('fpdoc');
  AssertEquals('invoking selects through the tab path', 'fpdoc',
    FForm.ShelfPageForTest);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.MergeCaptionFiltersToOneLayoutRow;
begin
  FForm.FilterCommandCenter('merge');
  AssertEquals('only the merge layout matches', 1, RowCount);
  AssertTrue('the layout row survives', HasTitle('Merge'));
end;

procedure TMainFormCommandCenterTests.EmptyQueryListsLayoutRows;
begin
  FForm.OpenCommandCenter;
  AssertTrue('layout rows list on an empty query', KindRows('Layout') > 0);
end;

procedure TMainFormCommandCenterTests.StagedRunFiltersToOneTestRow;
begin
  AssertTrue('the run stages through the shipped path',
    FForm.TestNoteRun('TCenterTests', 'TCenterTests.WantedTestRun=passed'));
  FForm.FilterCommandCenter('wantedtestrun');
  AssertEquals('only the staged run matches', 1, RowCount);
  AssertTrue('the test row survives', HasTitle('TCenterTests.WantedTestRun'));
  AssertEquals('it is a test with its state', 1, KindRows('Test (passed)'));
end;

procedure TMainFormCommandCenterTests.InvokingTestRevealsTheOutputPageAndDismisses;
begin
  AssertTrue('the run stages through the shipped path',
    FForm.TestNoteRun('TCenterTests', 'TCenterTests.WantedTestRun=passed'));
  FForm.StageShelfForTest('terminal', False);
  AssertEquals('the shelf starts away from the output page', 'terminal',
    FForm.ShelfPageForTest);
  FForm.FilterCommandCenter('wantedtestrun');
  AssertEquals('only the staged run matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest(
    'TCenterTests|TCenterTests.WantedTestRun=passed');
  AssertEquals('invoking reveals through the tab path', 'output',
    FForm.ShelfPageForTest);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.StateQueryMatchesTestRowByResultState;
begin
  AssertTrue('the passing run stages through the shipped path',
    FForm.TestNoteRun('TCenterTests', 'TCenterTests.SteadyRun=passed'));
  AssertTrue('the failing run stages through the shipped path',
    FForm.TestNoteRun('TCenterTests', 'TCenterTests.BrokenRun=failed'));
  FForm.FilterCommandCenter('failed');
  AssertEquals('only the failed run matches', 1, RowCount);
  AssertTrue('the failed row survives', HasTitle('TCenterTests.BrokenRun'));
end;

procedure TMainFormCommandCenterTests.EmptyRunListShowsNoTestRows;
begin
  FForm.OpenCommandCenter;
  AssertEquals('no test rows without a noted run', 0, KindRows('Test'));
end;

function CenterHelpSession(AForm: TMainForm; ACase: TTestCase): Integer;
var
  Error: string;
  Session: Integer;
  Source: TTyDocSource;
  Symbol: TTySymbolId;
begin
  Source := NewDocSource('src-workspace', 'D:\work\refs\docs', '1.0.0',
    dtWorkspace, dfFpdocXml);
  Session := AForm.Controller.StartHelpSession;
  Symbol := Default(TTySymbolId);
  Symbol.QualifiedPascalName := 'TCenterTarget.WantedDoc';
  Symbol.SymbolKind := skProcedure;
  Symbol.UnitName := 'center_target';
  Symbol.PackageId := 'pkg-center';
  Symbol.PackageVersion := '1.0.0';
  Symbol.CompilerVersion := '3.2.2';
  ACase.AssertTrue('help content registers through the shipped path',
    AForm.Controller.RegisterHelpContent(Session, Source,
    Symbol.QualifiedPascalName,
    '<element name="TCenterTarget.WantedDoc"><short>Does it.</short></element>',
    Error));
  ACase.AssertTrue('the documented symbol opens through the shipped path',
    AForm.Controller.OpenHelpSymbol(Session, Symbol, Error));
  Result := Session;
end;

procedure TMainFormCommandCenterTests.OpenedHelpFiltersToOneRow;
begin
  CenterHelpSession(FForm, Self);
  FForm.FilterCommandCenter('wanteddoc');
  AssertEquals('only the opened help document matches', 1, RowCount);
  AssertTrue('the help row survives', HasTitle('TCenterTarget.WantedDoc'));
  AssertEquals('it is help with its source', 1,
    KindRows('Help (src-workspace)'));
end;

procedure TMainFormCommandCenterTests.InvokingHelpRevealsTheHelpPageAndDismisses;
var
  Session: Integer;
begin
  Session := CenterHelpSession(FForm, Self);
  FForm.StageShelfForTest('terminal', False);
  AssertEquals('the shelf starts away from the help page', 'terminal',
    FForm.ShelfPageForTest);
  FForm.FilterCommandCenter('wanteddoc');
  AssertEquals('only the opened help document matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest('help:' + IntToStr(Session) +
    '|TCenterTarget.WantedDoc');
  AssertEquals('invoking reveals through the tab path', 'help',
    FForm.ShelfPageForTest);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.SourceIdQueryMatchesHelpRow;
begin
  CenterHelpSession(FForm, Self);
  FForm.FilterCommandCenter('src-workspace');
  AssertEquals('only the workspace help document matches', 1, RowCount);
  AssertTrue('the help row survives', HasTitle('TCenterTarget.WantedDoc'));
end;

procedure TMainFormCommandCenterTests.NoOpenedHelpShowsNoHelpRows;
begin
  FForm.OpenCommandCenter;
  AssertEquals('no help rows without an opened document', 0,
    KindRows('Help'));
end;

procedure TMainFormCommandCenterTests.StagedSettingsFilterToOneSettingRow;
begin
  FForm.Settings.Save;
  FForm.FilterCommandCenter('bottom-page');
  AssertEquals('only the staged setting matches', 1, RowCount);
  AssertTrue('the setting row survives', HasTitle('layout.bottom-page'));
end;

procedure TMainFormCommandCenterTests.InvokingSettingOpensTheSettingsDocumentAndDismisses;
begin
  FForm.Settings.Save;
  FForm.FilterCommandCenter('bottom-page');
  AssertEquals('only the staged setting matches', 1, RowCount);
  FForm.InvokeQuickPickItemForTest('setting:' +
    UserSettingsLayoutBottomPageKey);
  AssertEquals('invoking opens the settings document', 1,
    FForm.Controller.Documents.Count);
  AssertEquals('the opened document is the settings document',
    FForm.Settings.Path, FForm.Controller.Document.Path);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormCommandCenterTests.GroupQueryMatchesSettingRow;
begin
  FForm.Settings.Save;
  FForm.FilterCommandCenter('toolchain');
  AssertTrue('the toolchain setting row survives',
    Pos('default-toolchain-id | Setting (toolchain)', RowsText) > 0);
end;

procedure TMainFormCommandCenterTests.EmptyQueryListsSettingRows;
begin
  FForm.OpenCommandCenter;
  AssertEquals('the static settings catalog lists', 5, KindRows('Setting'));
end;

initialization
  RegisterTest(TMainFormCommandCenterTests);

end.
