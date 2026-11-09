unit test_mainform_commandcenter;

{$mode objfpc}{$H+}

interface

uses
  tyControls.ListBox, tyControls.Edit, LCLType,
  Classes, SysUtils, Controls, StdCtrls, fpcunit, testregistry,
  tyfpcode.core.settings, tyfpcode.doc.help, tyfpcode.doc.sources,
  tyfpcode.doc.symbolid, tyfpcode.lang.protocol, tyfpcode.mainform,
  tyfpcode.create.plan, tyfpcode.doc.explorer,
  test_support;

type
  TTyControlAccess = class(TControl);

  TMainFormCommandCenterTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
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

function TMainFormCommandCenterTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

procedure TMainFormCommandCenterTests.TheOverlayListsEveryShippedCommand;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertTrue('every shipped command lists', List.Items.Count >= 12);
  AssertTrue('the overlay is visible',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.TypedQueryFiltersToMatchingCommands;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  FForm.FilterCommandCenter('workbench.build');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the build command matches', 1, List.Items.Count);
  AssertTrue('the build row survives',
    Pos('workbench.build', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingStartCenterRunsItsButtonHandler;
var
  Host: TControl;
  List: TTyListBox;
begin
  Host := ChildNamed('WelcomeFrame');
  AssertTrue('the start center is up at launch', Host.Visible);
  FForm.OpenCommandCenter;
  FForm.FilterCommandCenter('workbench.startcenter');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the start center matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertTrue('with nothing else open, Welcome stays', Host.Visible);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.DismissingLeavesDocumentsUntouched;
begin
  FForm.OpenCommandCenter;
  FForm.CloseCommandCenter;
  AssertFalse('the overlay dismisses',
    ChildNamed('CommandCenterHost').Visible);
  AssertEquals('no document opened as a side effect', 0,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormCommandCenterTests.TheTitleButtonClosesAnOpenCommandCenter;
begin
  FForm.CommandCenterButton.Click;
  AssertTrue('the button opens it', ChildNamed('CommandCenterHost').Visible);
  FForm.CommandCenterButton.Click;
  AssertFalse('and closes it again', ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.LeavingTheCommandCenterClosesIt;
var
  Edit: TTyEdit;
begin
  FForm.OpenCommandCenter;
  Edit := ChildNamed('CommandCenterEdit') as TTyEdit;
  AssertTrue('the query notices focus', Assigned(Edit.OnEnter));
  Edit.OnEnter(Edit);
  FForm.Poll;
  AssertFalse('focus elsewhere closes it on the poll tick',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.EscapeFromAnywhereClosesTheCommandCenter;
var
  Key: Word;
begin
  FForm.OpenCommandCenter;
  Key := VK_ESCAPE;
  FForm.OnKeyDown(FForm, Key, []);
  AssertEquals('the form takes Escape', 0, Key);
  AssertFalse('and closes the command center',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.WorkspaceFileFiltersToOneRow;
var
  List: TTyListBox;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) +
    'cmdcenter-file-probe.pas', 'program Probe;');
  AssertTrue('the workspace opens', FForm.Workspace.OpenFolder(FRoot));
  FForm.FilterCommandCenter('cmdcenter-file-probe');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the workspace file matches', 1, List.Items.Count);
  AssertTrue('the workspace file row survives',
    Pos('cmdcenter-file-probe', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingWorkspaceFileOpensTheDocument;
var
  List: TTyListBox;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) +
    'cmdcenter-file-probe.pas', 'program Probe;');
  AssertTrue('the workspace opens', FForm.Workspace.OpenFolder(FRoot));
  FForm.FilterCommandCenter('cmdcenter-file-probe');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the workspace file matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking opens the file as a document', 1,
    FForm.Controller.Documents.Count);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.ProjectUnitFiltersThroughTheProject;
var
  List: TTyListBox;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the project unit matches', 1, List.Items.Count);
  AssertTrue('the project file row survives',
    Pos('helper.pas', List.Items.Text) > 0);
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
  List: TTyListBox;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged symbol matches', 1, List.Items.Count);
  AssertTrue('the symbol row survives',
    Pos('DoSaveProbe', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingSymbolOpensTheDocumentAndDismisses;
var
  List: TTyListBox;
  Staged: TTyLangItems;
  TargetPath: string;
begin
  TargetPath := IncludeTrailingPathDelimiter(FRoot) + 'sym_target.pas';
  WriteTestFile(TargetPath, 'unit sym_target;');
  SetLength(Staged, 1);
  Staged[0] := NewStagedOutlineItem('DoSaveProbe', TargetPath, 12, 1);
  FForm.Controller.SetOutlineForTest(TargetPath, 1, Staged);
  FForm.FilterCommandCenter('dosaveprobe');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged symbol matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking opens the file as a document', 1,
    FForm.Controller.Documents.Count);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.EmptyOutlineListsNoSymbolRows;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('no symbol rows without an outline', 0,
    Pos('Document symbol', List.Items.Text));
end;

procedure TMainFormCommandCenterTests.StagedProjectFiltersToOneRow;
var
  List: TTyListBox;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged project matches', 1, List.Items.Count);
  AssertTrue('the project row survives',
    Pos('build_modes.lpi', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingProjectOpensThroughTheProjectPathAndDismisses;
var
  List: TTyListBox;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged project matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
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
var
  List: TTyListBox;
begin
  AssertTrue('the package fixture must open',
    FForm.Controller.OpenPackage(LpkFixturePath('minimal.lpk')));
  FForm.FilterCommandCenter('minimal.lpk');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged package matches', 1, List.Items.Count);
  AssertTrue('the package row survives',
    Pos('minimal.lpk', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.EmptyGraphListsNoProjectOrPackageRows;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('no project rows without an open graph', 0,
    Pos('Project: ', List.Items.Text));
  AssertEquals('no package rows without an open graph', 0,
    Pos('Package: ', List.Items.Text));
end;

procedure TMainFormCommandCenterTests.StagedTemplateFiltersToOneRow;
var
  List: TTyListBox;
begin
  FForm.FilterCommandCenter('console');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the catalog template matches', 1, List.Items.Count);
  AssertTrue('the template row survives',
    Pos('Console Project', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingTemplateSelectsThroughTheTemplatePathAndDismisses;
var
  Error: string;
  List: TTyListBox;
  Plan: TTyGenerationPlan;
begin
  FForm.FilterCommandCenter('console');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the catalog template matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
  Plan := FForm.Controller.BuildCreationPlan(Error);
  AssertNotNull('invoking selects through the template path', Plan);
  Plan.Free;
end;

procedure TMainFormCommandCenterTests.StagedApiMemberFiltersToOneRow;
var
  ApiRows: Integer;
  Found: TTyApiNodes;
  List: TTyListBox;
  Row: Integer;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  ApiRows := 0;
  for Row := 0 to List.Items.Count - 1 do
    if Pos('API member: ', List.Items[Row]) = 1 then
      Inc(ApiRows);
  AssertEquals('only the staged API member matches', 1, ApiRows);
  AssertTrue('the API member row survives',
    Pos('TApiProbe.WantedProbe', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingApiMemberOpensTheDocumentAndDismisses;
var
  ApiRows: Integer;
  List: TTyListBox;
  Row: Integer;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  ApiRows := 0;
  for Row := 0 to List.Items.Count - 1 do
    if Pos('API member: ', List.Items[Row]) = 1 then
      Inc(ApiRows);
  AssertEquals('only the staged API member matches', 1, ApiRows);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking opens the file as a document', 1,
    FForm.Controller.Documents.Count);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.EmptyCatalogsListNoTemplateOrApiRows;
var
  List: TTyListBox;
begin
  FForm.Controller.TemplateCatalog.Clear;
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('no template rows without a registered catalog', 0,
    Pos('Template: ', List.Items.Text));
  AssertEquals('no API rows without staged members', 0,
    Pos('API member', List.Items.Text));
end;

procedure TMainFormCommandCenterTests.StagedWorkspaceSymbolFiltersToOneWorkspaceRow;
var
  List: TTyListBox;
  Row: Integer;
  Staged: TTyLangItems;
  TargetPath: string;
  WorkspaceRows: Integer;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  WorkspaceRows := 0;
  for Row := 0 to List.Items.Count - 1 do
    if Pos('Workspace symbol: ', List.Items[Row]) = 1 then
      Inc(WorkspaceRows);
  AssertEquals('only the staged workspace symbol matches', 1, WorkspaceRows);
  AssertTrue('the workspace row survives',
    Pos('TApiProbe.WantedProbe', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingWorkspaceSymbolOpensTheDocumentAndDismisses;
var
  List: TTyListBox;
  Row: Integer;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  List.ItemIndex := -1;
  for Row := 0 to List.Items.Count - 1 do
    if Pos('Workspace symbol: ', List.Items[Row]) = 1 then
      List.ItemIndex := Row;
  AssertTrue('the workspace row is selectable', List.ItemIndex >= 0);
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking opens the file as a document', 1,
    FForm.Controller.Documents.Count);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.UnitNameQueryMatchesWorkspaceRow;
var
  List: TTyListBox;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertTrue('the workspace row survives a unit-name query',
    Pos('Workspace symbol: TApiProbe.WantedProbe', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.EmptyExplorerListsNoWorkspaceRows;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('no workspace rows without staged nodes', 0,
    Pos('Workspace symbol: ', List.Items.Text));
end;

procedure TMainFormCommandCenterTests.PrefixFiltersOverlayToOneWorkspaceRow;
var
  ApiRows: Integer;
  List: TTyListBox;
  Row: Integer;
  Staged: TTyLangItems;
  TargetPath: string;
  WorkspaceRows: Integer;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  WorkspaceRows := 0;
  ApiRows := 0;
  for Row := 0 to List.Items.Count - 1 do
  begin
    if Pos('Workspace symbol: ', List.Items[Row]) = 1 then
      Inc(WorkspaceRows);
    if Pos('API member: ', List.Items[Row]) = 1 then
      Inc(ApiRows);
  end;
  AssertEquals('the prefix keeps one workspace row', 1, WorkspaceRows);
  AssertEquals('the prefix keeps API rows out', 0, ApiRows);
end;

procedure TMainFormCommandCenterTests.UnknownPrefixStillFindsOnOverlay;
var
  List: TTyListBox;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertTrue('an unknown prefix still finds the row',
    Pos('Workspace symbol: TApiProbe.WantedProbe', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.OutlineResponseFeedsOneWorkspaceRow;
var
  List: TTyListBox;
  Response: TTyLangResponse;
  Row: Integer;
  TargetPath: string;
  WorkspaceRows: Integer;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  WorkspaceRows := 0;
  for Row := 0 to List.Items.Count - 1 do
    if Pos('Workspace symbol: ', List.Items[Row]) = 1 then
      Inc(WorkspaceRows);
  AssertEquals('the fed outline answers one workspace row', 1,
    WorkspaceRows);
end;

procedure TMainFormCommandCenterTests.RefeedWithMovedLineKeepsOneWorkspaceRow;
var
  List: TTyListBox;
  Response: TTyLangResponse;
  Row: Integer;
  TargetPath: string;
  WorkspaceRows: Integer;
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
  List := ChildNamed('CommandCenterList') as TTyListBox;
  WorkspaceRows := 0;
  for Row := 0 to List.Items.Count - 1 do
    if Pos('Workspace symbol: ', List.Items[Row]) = 1 then
      Inc(WorkspaceRows);
  AssertEquals('a moved member still answers once', 1, WorkspaceRows);
  AssertTrue('the row carries the new line',
    Pos('fed_target.pas:20', List.Items.Text) > 0);
end;

const
  CenterDesignerScenePayload =
    '{"children":[{"class":"TATButton","name":"SaveButton",' +
    '"caption":"Save"}]}';

procedure TMainFormCommandCenterTests.StagedFormFiltersToOneRow;
var
  List: TTyListBox;
begin
  FForm.StageDesignerSceneForTest('MainForm', 'TTyForm',
    CenterDesignerScenePayload);
  FForm.FilterCommandCenter('mainform');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged form matches', 1, List.Items.Count);
  AssertTrue('the form row survives',
    Pos('MainForm', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingFormSelectsThroughTheSelectionPathAndDismisses;
var
  List: TTyListBox;
begin
  FForm.StageDesignerSceneForTest('MainForm', 'TTyForm',
    CenterDesignerScenePayload);
  FForm.FilterCommandCenter('mainform');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged form matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking selects through the selection path', 'MainForm',
    FForm.DesignerSelectedPrimary);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.StagedComponentFiltersToOneRowByClassName;
var
  List: TTyListBox;
begin
  FForm.StageDesignerSceneForTest('MainForm', 'TTyForm',
    CenterDesignerScenePayload);
  FForm.FilterCommandCenter('tatbutton');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged component matches', 1, List.Items.Count);
  AssertTrue('the component row survives',
    Pos('SaveButton', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingComponentSelectsAndDismisses;
var
  List: TTyListBox;
begin
  FForm.StageDesignerSceneForTest('MainForm', 'TTyForm',
    CenterDesignerScenePayload);
  FForm.FilterCommandCenter('savebutton');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged component matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking selects through the selection path', 'SaveButton',
    FForm.DesignerSelectedPrimary);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.EmptyStructureListsNoFormOrComponentRows;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('no form rows without a staged scene', 0,
    Pos('Form: ', List.Items.Text));
  AssertEquals('no component rows without a staged scene', 0,
    Pos('Component: ', List.Items.Text));
end;

procedure TMainFormCommandCenterTests.FpdocFiltersToOneLayoutRow;
var
  List: TTyListBox;
begin
  FForm.FilterCommandCenter('fpdoc');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the fpdoc layout matches', 1, List.Items.Count);
  AssertTrue('the layout row survives',
    Pos('Fpdoc', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingLayoutSelectsThePageThroughTheTabPathAndDismisses;
var
  List: TTyListBox;
begin
  FForm.FilterCommandCenter('fpdoc');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the fpdoc layout matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking selects through the tab path', 'fpdoc',
    FForm.ShelfPageForTest);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.MergeCaptionFiltersToOneLayoutRow;
var
  List: TTyListBox;
begin
  FForm.FilterCommandCenter('merge');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the merge layout matches', 1, List.Items.Count);
  AssertTrue('the layout row survives',
    Pos('Merge', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.EmptyQueryListsLayoutRows;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertTrue('layout rows list on an empty query',
    Pos('Layout: ', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.StagedRunFiltersToOneTestRow;
var
  List: TTyListBox;
begin
  AssertTrue('the run stages through the shipped path',
    FForm.TestNoteRun('TCenterTests', 'TCenterTests.WantedTestRun=passed'));
  FForm.FilterCommandCenter('wantedtestrun');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged run matches', 1, List.Items.Count);
  AssertTrue('the test row survives',
    Pos('TCenterTests.WantedTestRun', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingTestRevealsTheOutputPageAndDismisses;
var
  List: TTyListBox;
begin
  AssertTrue('the run stages through the shipped path',
    FForm.TestNoteRun('TCenterTests', 'TCenterTests.WantedTestRun=passed'));
  FForm.StageShelfForTest('terminal', False);
  AssertEquals('the shelf starts away from the output page', 'terminal',
    FForm.ShelfPageForTest);
  FForm.FilterCommandCenter('wantedtestrun');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged run matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking reveals through the tab path', 'output',
    FForm.ShelfPageForTest);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.StateQueryMatchesTestRowByResultState;
var
  List: TTyListBox;
begin
  AssertTrue('the passing run stages through the shipped path',
    FForm.TestNoteRun('TCenterTests', 'TCenterTests.SteadyRun=passed'));
  AssertTrue('the failing run stages through the shipped path',
    FForm.TestNoteRun('TCenterTests', 'TCenterTests.BrokenRun=failed'));
  FForm.FilterCommandCenter('failed');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the failed run matches', 1, List.Items.Count);
  AssertTrue('the failed row survives',
    Pos('TCenterTests.BrokenRun', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.EmptyRunListShowsNoTestRows;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('no test rows without a noted run', 0,
    Pos('Test: ', List.Items.Text));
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
var
  List: TTyListBox;
begin
  CenterHelpSession(FForm, Self);
  FForm.FilterCommandCenter('wanteddoc');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the opened help document matches', 1, List.Items.Count);
  AssertTrue('the help row survives',
    Pos('TCenterTarget.WantedDoc', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingHelpRevealsTheHelpPageAndDismisses;
var
  List: TTyListBox;
begin
  CenterHelpSession(FForm, Self);
  FForm.StageShelfForTest('terminal', False);
  AssertEquals('the shelf starts away from the help page', 'terminal',
    FForm.ShelfPageForTest);
  FForm.FilterCommandCenter('wanteddoc');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the opened help document matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking reveals through the tab path', 'help',
    FForm.ShelfPageForTest);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.SourceIdQueryMatchesHelpRow;
var
  List: TTyListBox;
begin
  CenterHelpSession(FForm, Self);
  FForm.FilterCommandCenter('src-workspace');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the workspace help document matches', 1,
    List.Items.Count);
  AssertTrue('the help row survives',
    Pos('TCenterTarget.WantedDoc', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.NoOpenedHelpShowsNoHelpRows;
var
  List: TTyListBox;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('no help rows without an opened document', 0,
    Pos('Help: ', List.Items.Text));
end;

procedure TMainFormCommandCenterTests.StagedSettingsFilterToOneSettingRow;
var
  List: TTyListBox;
begin
  FForm.Settings.Save;
  FForm.FilterCommandCenter('bottom-page');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged setting matches', 1, List.Items.Count);
  AssertTrue('the setting row survives',
    Pos('layout.bottom-page', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.InvokingSettingOpensTheSettingsDocumentAndDismisses;
var
  List: TTyListBox;
begin
  FForm.Settings.Save;
  FForm.FilterCommandCenter('bottom-page');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertEquals('only the staged setting matches', 1, List.Items.Count);
  List.ItemIndex := 0;
  TTyControlAccess(List).DblClick;
  AssertEquals('invoking opens the settings document', 1,
    FForm.Controller.Documents.Count);
  AssertEquals('the opened document is the settings document',
    FForm.Settings.Path, FForm.Controller.Document.Path);
  AssertFalse('the overlay dismisses after invoke',
    ChildNamed('CommandCenterHost').Visible);
end;

procedure TMainFormCommandCenterTests.GroupQueryMatchesSettingRow;
var
  List: TTyListBox;
begin
  FForm.Settings.Save;
  FForm.FilterCommandCenter('toolchain');
  List := ChildNamed('CommandCenterList') as TTyListBox;
  AssertTrue('the toolchain setting row survives',
    Pos('Setting: default-toolchain-id (toolchain)', List.Items.Text) > 0);
end;

procedure TMainFormCommandCenterTests.EmptyQueryListsSettingRows;
var
  List: TTyListBox;
  Row: Integer;
  SettingRows: Integer;
begin
  FForm.OpenCommandCenter;
  List := ChildNamed('CommandCenterList') as TTyListBox;
  SettingRows := 0;
  for Row := 0 to List.Items.Count - 1 do
    if Pos('Setting: ', List.Items[Row]) = 1 then
      Inc(SettingRows);
  AssertEquals('the static settings catalog lists', 5, SettingRows);
end;

initialization
  RegisterTest(TMainFormCommandCenterTests);

end.
