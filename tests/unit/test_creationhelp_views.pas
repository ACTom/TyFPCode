unit test_creationhelp_views;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  test_tree_support,
  tyfpcode.core.document, tyfpcode.build.diagnostics,
  tyfpcode.core.treesurface, tyfpcode.create.manifest,
  tyfpcode.create.plan,
  tyfpcode.doc.symbolid, tyfpcode.doc.sources, tyfpcode.doc.help,
  tyfpcode.doc.explorer, tyfpcode.doc.fpdoc,
  tyfpcode.ui.creationplanview, tyfpcode.ui.helpview,
  tyfpcode.ui.apiexplorerview, tyfpcode.ui.fpdocview;

type
  TFakeHelpSurface = class(TInterfacedObject, ITyHelpSurface)
  private
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property Rows: TStringList read FRows;
  end;

  TFakeApiExplorerSurface = class(TInterfacedObject, ITyApiExplorerSurface)
  private
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property Rows: TStringList read FRows;
  end;

  TFakeFpdocSurface = class(TInterfacedObject, ITyFpdocSurface)
  private
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property Rows: TStringList read FRows;
  end;

  TTemplateViewTests = class(TTestCase)
  private
    function NewManifest(const ATemplateId, ADisplayName: string;
      AKind: TTyTemplateAssetKind): TTyTemplateManifest;
  published
    procedure ThePlanListsFilesThenActions;
    procedure AConflictCarriesItsReason;
    procedure ACheckedViolationMarksItsFile;
    procedure NilPlanRendersItsIdleLine;
    procedure TemplatesGroupByCategory;
  end;

  THelpViewTests = class(TTestCase)
  private
    function SampleSymbol: TTySymbolId;
    function WorkspaceSource: TTyDocSource;
    function CachedSource: TTyDocSource;
    function NewChain: TTyDocChain;
  published
    procedure NilSessionRendersItsIdleLine;
    procedure OpenSymbolRendersTitleSourceAndContent;
    procedure AmbiguousSourcesRenderTheQualifiedChoice;
    procedure EmptySymbolRendersTheFallbackChain;
    procedure StableDiagnosticRendersBasisAndOriginal;
    procedure UnknownDiagnosticNamesItsOriginalLine;
  end;

  TApiExplorerViewTests = class(TTestCase)
  private
    function SampleNode(const AQualified, ASignature,
      AVisibility: string; ADocumented: Boolean): TTyApiNode;
  published
    procedure EmptyNodesRenderTheirIdleLine;
    procedure NodesRenderKindSignatureVisibilityAndDocMark;
    procedure RowCapTruncatesWithNotice;
  end;

  TFpdocViewTests = class(TTestCase)
  published
    procedure EmptyRendersItsIdleLine;
    procedure CoverageNamesTotalsAndUndocumentedSymbols;
    procedure PreviewNamesTheNodeAndItsContent;
    procedure EmptyPreviewRendersItsIdleLine;
    procedure DiagnosticsNameKindNodeAndMessage;
    procedure NoDiagnosticsRenderTheirIdleLine;
  end;

implementation

constructor TFakeHelpSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeHelpSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeHelpSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeHelpSurface.BeginUpdate;
begin
end;

procedure TFakeHelpSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeHelpSurface.EndUpdate;
begin
end;

constructor TFakeApiExplorerSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeApiExplorerSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeApiExplorerSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeApiExplorerSurface.BeginUpdate;
begin
end;

procedure TFakeApiExplorerSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeApiExplorerSurface.EndUpdate;
begin
end;

constructor TFakeFpdocSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeFpdocSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeFpdocSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeFpdocSurface.BeginUpdate;
begin
end;

procedure TFakeFpdocSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeFpdocSurface.EndUpdate;
begin
end;

function TTemplateViewTests.NewManifest(const ATemplateId,
  ADisplayName: string; AKind: TTyTemplateAssetKind): TTyTemplateManifest;
begin
  Result := TTyTemplateManifest.Create(ATemplateId, ADisplayName,
    TemplateSourceBuiltin, '1.0.0', AKind);
end;

procedure TTemplateViewTests.ThePlanListsFilesThenActions;
var
  Children, ThenChildren: TTyTreeNodeIds;
  Plan: TTyGenerationPlan;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  Roots: TTyTreeNodeIds;
  View: TTyCreationPlanView;
begin
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0.0',
    TemplateSourceBuiltin);
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyCreationPlanView.Create(SurfaceRef);
  try
    Plan.AddDirectory('src');
    Plan.AddTextFile('src/main.pas', PlanTextEncodingUtf8,
      PlanLineEndingCrlf, 'unit main;'#13#10);
    Plan.AddTextFile('readme.txt', PlanTextEncodingUtf8,
      PlanLineEndingLf, 'hello'#10);
    Plan.AddPostAction(PostActionOpenDocument, 'src/main.pas');
    Plan.Resolve;
    View.Render(Plan);
    Roots := Surface.ChildrenOf(TyNoTreeNode);
    AssertEquals('a Files node and a Then node', 2, Length(Roots));
    AssertEquals('Files comes first', 'Files', Surface.TextOf(Roots[0]));
    AssertEquals('Then comes second', 'Then', Surface.TextOf(Roots[1]));
    Children := Surface.ChildrenOf(Roots[0]);
    AssertEquals('one child per target path', 3, Length(Children));
    AssertEquals('the directory', 'create-dir src',
      Surface.TextOf(Children[0]));
    AssertEquals('the first file', 'create-file src/main.pas',
      Surface.TextOf(Children[1]));
    AssertEquals('the second file', 'create-file readme.txt',
      Surface.TextOf(Children[2]));
    AssertEquals('no conflict, no warning icon', 'file-plus',
      Surface.IconOf(Children[1]));
    ThenChildren := Surface.ChildrenOf(Roots[1]);
    AssertEquals('one post-action', 1, Length(ThenChildren));
    AssertEquals('the post-action reads as it did',
      'post-action OpenDocument src/main.pas',
      Surface.TextOf(ThenChildren[0]));
  finally
    View.Free;
    Plan.Free;
  end;
end;

procedure TTemplateViewTests.AConflictCarriesItsReason;
var
  Children, Reason: TTyTreeNodeIds;
  Plan: TTyGenerationPlan;
  Roots: TTyTreeNodeIds;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTyCreationPlanView;
begin
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0.0',
    TemplateSourceBuiltin);
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyCreationPlanView.Create(SurfaceRef);
  try
    Plan.AddTextFile('src/main.pas', PlanTextEncodingUtf8,
      PlanLineEndingLf, 'unit main;'#10);
    Plan.AddTextFile('other.pas', PlanTextEncodingUtf8,
      PlanLineEndingLf, 'unit other;'#10);
    Plan.AddConflict('src/main.pas', 'silent-overwrite',
      'differs on disk', '');
    Plan.Resolve;
    View.Render(Plan);
    Roots := Surface.ChildrenOf(TyNoTreeNode);
    AssertEquals('no Then node without actions', 1, Length(Roots));
    Children := Surface.ChildrenOf(Roots[0]);
    AssertEquals('the conflicting path carries the warning icon',
      'triangle-alert', Surface.IconOf(Children[0]));
    AssertEquals('the other path does not', 'file-plus',
      Surface.IconOf(Children[1]));
    Reason := Surface.ChildrenOf(Children[0]);
    AssertEquals('the reason is the one child', 1, Length(Reason));
    AssertEquals('the reason reads kind and detail',
      'silent-overwrite: differs on disk', Surface.TextOf(Reason[0]));
    AssertEquals('the other path has no child', 0,
      Length(Surface.ChildrenOf(Children[1])));
  finally
    View.Free;
    Plan.Free;
  end;
end;

procedure TTemplateViewTests.ACheckedViolationMarksItsFile;
var
  Children, Reason: TTyTreeNodeIds;
  Plan: TTyGenerationPlan;
  Roots: TTyTreeNodeIds;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  Violations: TTyPlanViolations;
  View: TTyCreationPlanView;
begin
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0.0',
    TemplateSourceBuiltin);
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyCreationPlanView.Create(SurfaceRef);
  try
    Plan.AddTextFile('main.pas', PlanTextEncodingUtf8, PlanLineEndingLf,
      'unit main;'#10);
    Plan.Resolve;
    SetLength(Violations, 1);
    Violations[0].Reason := PlanReasonSilentOverwrite;
    Violations[0].Target := 'main.pas';
    Violations[0].Detail := 'differs and carries no overwrite decision';
    View.Render(Plan, Violations);
    Roots := Surface.ChildrenOf(TyNoTreeNode);
    Children := Surface.ChildrenOf(Roots[0]);
    AssertEquals('the file carries the warning icon', 'triangle-alert',
      Surface.IconOf(Children[0]));
    Reason := Surface.ChildrenOf(Children[0]);
    AssertEquals('the check names its reason',
      'silent-overwrite: differs and carries no overwrite decision',
      Surface.TextOf(Reason[0]));
  finally
    View.Free;
    Plan.Free;
  end;
end;

procedure TTemplateViewTests.NilPlanRendersItsIdleLine;
var
  Roots: TTyTreeNodeIds;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTyCreationPlanView;
begin
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyCreationPlanView.Create(SurfaceRef);
  try
    View.Render(nil);
    Roots := Surface.ChildrenOf(TyNoTreeNode);
    AssertEquals('a missing plan renders one node', 1, Length(Roots));
    AssertEquals('the idle node names the missing plan',
      'No plan preview: select a template and build a plan.',
      Surface.TextOf(Roots[0]));
  finally
    View.Free;
  end;
end;

procedure TTemplateViewTests.TemplatesGroupByCategory;
var
  Catalog: TTyTemplateCatalog;
  Groups: TTyTemplateGroups;
begin
  Catalog := TTyTemplateCatalog.Create;
  try
    AssertEquals('an empty catalog has no group', 0,
      Length(GroupTemplatesByCategory(Catalog)));
    Catalog.Register(NewManifest('tpl.unit', 'Pascal Unit', takItem));
    Catalog.Register(NewManifest('tpl.console', 'Console Project',
      takProject));
    Catalog.Register(NewManifest('tpl.library', 'Library Project',
      takProject));
    Groups := GroupTemplatesByCategory(Catalog);
    AssertEquals('projects and items', 2, Length(Groups));
    AssertEquals('projects come first', 'Projects', Groups[0].Caption);
    AssertEquals('two projects', 2, Length(Groups[0].Templates));
    AssertEquals('in catalog order', 'tpl.console',
      Groups[0].Templates[0].TemplateId);
    AssertEquals('items follow', 'Items', Groups[1].Caption);
    AssertEquals('one item', 1, Length(Groups[1].Templates));
    AssertEquals('the item is the unit', 'tpl.unit',
      Groups[1].Templates[0].TemplateId);
  finally
    Catalog.Free;
  end;
end;

function THelpViewTests.SampleSymbol: TTySymbolId;
begin
  Result := Default(TTySymbolId);
  Result.QualifiedPascalName := 'TRefsTarget.Wanted';
  Result.SymbolKind := skProcedure;
  Result.SymbolKindName := 'Procedure';
  Result.UnitName := 'refs_target';
  Result.UnitPath := 'D:\work\refs';
  Result.DeclarationPath := 'D:\work\refs\refs_target.pas';
  Result.DeclarationLine := 10;
  Result.DeclarationColumn := 14;
  Result.PackageId := 'pkg-refs';
  Result.PackageVersion := '1.0.0';
  Result.CompilerVersion := '3.2.2';
  Result.LazarusVersion := '4.8.0.0';
  Result.TargetCpu := 'x86_64';
  Result.TargetOs := 'win64';
  Result.WidgetSet := 'win32';
  Result.Locale := 'en';
end;

function THelpViewTests.WorkspaceSource: TTyDocSource;
begin
  Result := NewDocSource('src-workspace', 'D:\work\refs\docs',
    '1.0.0', dtWorkspace, dfFpdocXml);
end;

function THelpViewTests.CachedSource: TTyDocSource;
begin
  Result := NewDocSource('src-rtl-cached', 'C:\lazarus\docs\chm\rtl.chm',
    '3.2.2', dtCachedOfficial, dfChm);
end;

function THelpViewTests.NewChain: TTyDocChain;
begin
  Result := TTyDocChain.Create;
  Result.Register(WorkspaceSource);
  Result.Register(CachedSource);
end;

procedure THelpViewTests.NilSessionRendersItsIdleLine;
var
  Surface: TFakeHelpSurface;
  View: TTyHelpView;
begin
  Surface := TFakeHelpSurface.Create;
  View := TTyHelpView.Create(ITyHelpSurface(Surface));
  try
    View.RenderSession(nil);
    AssertEquals('a missing session renders one row', 1, View.RowCount);
    AssertEquals('the idle row names the missing session',
      'No help session is open.', View.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure THelpViewTests.OpenSymbolRendersTitleSourceAndContent;
var
  Chain: TTyDocChain;
  Error: string;
  Session: TTyHelpSession;
  Surface: TFakeHelpSurface;
  View: TTyHelpView;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  Surface := TFakeHelpSurface.Create;
  View := TTyHelpView.Create(ITyHelpSurface(Surface));
  try
    Session.RegisterContent(WorkspaceSource, 'TRefsTarget.Wanted',
      '<element name="TRefsTarget.Wanted">' +
      '<short>Does the wanted thing.</short></element>');
    AssertTrue('the documented symbol opens',
      Session.OpenSymbol(SampleSymbol, Chain, Error));
    View.RenderSession(Session);
    AssertTrue('the title names the symbol',
      Pos('TRefsTarget.Wanted', Surface.Rows.Text) > 0);
    AssertTrue('the source row names the workspace tier',
      Pos('workspace', Surface.Rows.Text) > 0);
    AssertTrue('the source row names the version',
      Pos('1.0.0', Surface.Rows.Text) > 0);
    AssertTrue('the rendered content reaches the surface',
      Pos('Does the wanted thing', Surface.Rows.Text) > 0);
  finally
    View.Free;
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpViewTests.AmbiguousSourcesRenderTheQualifiedChoice;
var
  Chain: TTyDocChain;
  Error: string;
  Session: TTyHelpSession;
  Surface: TFakeHelpSurface;
  View: TTyHelpView;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  Surface := TFakeHelpSurface.Create;
  View := TTyHelpView.Create(ITyHelpSurface(Surface));
  try
    Session.RegisterContent(WorkspaceSource, 'TRefsTarget.Wanted',
      '<element name="TRefsTarget.Wanted"><short>Local.</short></element>');
    Session.RegisterContent(CachedSource, 'TRefsTarget.Wanted',
      '<html><body><p>Cached.</p></body></html>');
    AssertFalse('two documented sources never open silently',
      Session.OpenSymbol(SampleSymbol, Chain, Error));
    View.RenderSession(Session);
    AssertTrue('the choice asks for qualification',
      Pos('needs a qualified choice', Surface.Rows.Text) > 0);
    AssertTrue('the choice names the workspace source',
      Pos('src-workspace', Surface.Rows.Text) > 0);
    AssertTrue('the choice names the cached source',
      Pos('src-rtl-cached', Surface.Rows.Text) > 0);
  finally
    View.Free;
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpViewTests.EmptySymbolRendersTheFallbackChain;
var
  Chain: TTyDocChain;
  Error: string;
  Session: TTyHelpSession;
  Surface: TFakeHelpSurface;
  View: TTyHelpView;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  Surface := TFakeHelpSurface.Create;
  View := TTyHelpView.Create(ITyHelpSurface(Surface));
  try
    Session.RegisterContent(WorkspaceSource, 'TSomeOther.Thing',
      '<element name="TSomeOther.Thing"><short>Other.</short></element>');
    AssertFalse('an undocumented symbol never opens',
      Session.OpenSymbol(SampleSymbol, Chain, Error));
    View.RenderSession(Session);
    AssertTrue('the fallback chain renders its first offer',
      Pos('fallback: declaration', Surface.Rows.Text) > 0);
    AssertTrue('the fallback chain renders its last offer',
      Pos('fallback: text-search', Surface.Rows.Text) > 0);
    AssertTrue('the fallback reason names the chain order',
      Pos('chain order', Surface.Rows.Text) > 0);
  finally
    View.Free;
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpViewTests.StableDiagnosticRendersBasisAndOriginal;
var
  Diagnostic: TCompilerDiagnostic;
  Explain: TTyDiagnosticHelp;
  Line: string;
  Session: TTyHelpSession;
  Surface: TFakeHelpSurface;
  View: TTyHelpView;
begin
  Line := 'unit1.pas(10,14) Error: (E2003) Undeclared identifier "Foo"';
  AssertTrue('the stable-code line parses',
    TCompilerDiagnosticParser.TryParse(Line, Diagnostic));
  Session := TTyHelpSession.Create;
  Surface := TFakeHelpSurface.Create;
  View := TTyHelpView.Create(ITyHelpSurface(Surface));
  try
    Explain := Session.ExplainDiagnostic(Diagnostic, '3.2.2');
    AssertTrue('a stable code explains', Explain.HasHelp);
    View.RenderDiagnostic(Explain);
    AssertTrue('the basis names the stable code',
      Pos('E2003', Surface.Rows.Text) > 0);
    AssertTrue('the toolchain version travels with the basis',
      Pos('3.2.2', Surface.Rows.Text) > 0);
    AssertTrue('the original text stays byte-identical',
      Pos(Line, Surface.Rows.Text) > 0);
  finally
    View.Free;
    Session.Free;
  end;
end;

procedure THelpViewTests.UnknownDiagnosticNamesItsOriginalLine;
var
  Diagnostic: TCompilerDiagnostic;
  Explain: TTyDiagnosticHelp;
  Line: string;
  Session: TTyHelpSession;
  Surface: TFakeHelpSurface;
  View: TTyHelpView;
begin
  Line := 'unit1.pas(10,14) Error: (E2003) Undeclared identifier "Foo"';
  AssertTrue('the unknown line still parses',
    TCompilerDiagnosticParser.TryParse(Line, Diagnostic));
  Session := TTyHelpSession.Create;
  Surface := TFakeHelpSurface.Create;
  View := TTyHelpView.Create(ITyHelpSurface(Surface));
  try
    Explain := Session.ExplainDiagnostic(Diagnostic, '9.9.9-unknown');
    View.RenderDiagnostic(Explain);
    AssertTrue('the surface always names the original line',
      Pos(Line, Surface.Rows.Text) > 0);
  finally
    View.Free;
    Session.Free;
  end;
end;

function TApiExplorerViewTests.SampleNode(const AQualified, ASignature,
  AVisibility: string; ADocumented: Boolean): TTyApiNode;
begin
  Result := Default(TTyApiNode);
  Result.Kind := akMember;
  Result.QualifiedName := AQualified;
  Result.ShortName := AQualified;
  Result.Signature := ASignature;
  Result.Visibility := AVisibility;
  Result.HasDocumentation := ADocumented;
end;

procedure TApiExplorerViewTests.EmptyNodesRenderTheirIdleLine;
var
  Nodes: TTyApiNodes;
  Surface: TFakeApiExplorerSurface;
  View: TTyApiExplorerView;
begin
  SetLength(Nodes, 0);
  Surface := TFakeApiExplorerSurface.Create;
  View := TTyApiExplorerView.Create(ITyApiExplorerSurface(Surface));
  try
    View.RenderNodes(Nodes);
    AssertEquals('no nodes render one row', 1, View.RowCount);
    AssertEquals('the idle row names the empty graph',
      'No symbol graph is loaded.', View.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TApiExplorerViewTests.NodesRenderKindSignatureVisibilityAndDocMark;
var
  Nodes: TTyApiNodes;
  Surface: TFakeApiExplorerSurface;
  View: TTyApiExplorerView;
begin
  SetLength(Nodes, 2);
  Nodes[0] := SampleNode('TRefsTarget.Wanted',
    'procedure Wanted;', 'published', True);
  Nodes[1] := SampleNode('TRefsTarget.Hidden', '', '', False);
  Surface := TFakeApiExplorerSurface.Create;
  View := TTyApiExplorerView.Create(ITyApiExplorerSurface(Surface));
  try
    View.RenderNodes(Nodes);
    AssertEquals('the heading plus two nodes render', 3, View.RowCount);
    AssertTrue('the heading counts the nodes',
      Pos('2 nodes', View.Rows[0]) > 0);
    AssertTrue('the member row names its kind',
      Pos('member TRefsTarget.Wanted', View.Rows[1]) > 0);
    AssertTrue('the member row carries its signature',
      Pos('procedure Wanted;', View.Rows[1]) > 0);
    AssertTrue('the member row carries its visibility',
      Pos('published', View.Rows[1]) > 0);
    AssertTrue('the documented member is marked',
      Pos('(documented)', View.Rows[1]) > 0);
    AssertTrue('an undocumented member carries no doc mark',
      Pos('(documented)', View.Rows[2]) = 0);
  finally
    View.Free;
  end;
end;

procedure TApiExplorerViewTests.RowCapTruncatesWithNotice;
var
  Index: Integer;
  Nodes: TTyApiNodes;
  Surface: TFakeApiExplorerSurface;
  View: TTyApiExplorerView;
begin
  SetLength(Nodes, ApiExplorerViewMaxRows + 1);
  for Index := 0 to High(Nodes) do
    Nodes[Index] := SampleNode('Unit.Member' + IntToStr(Index),
      '', '', False);
  Surface := TFakeApiExplorerSurface.Create;
  View := TTyApiExplorerView.Create(ITyApiExplorerSurface(Surface));
  try
    View.RenderNodes(Nodes);
    AssertTrue('the overflow names its truncation',
      Pos('truncated at ' + IntToStr(ApiExplorerViewMaxRows) + ' rows.',
        View.Rows[View.RowCount - 1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TFpdocViewTests.EmptyRendersItsIdleLine;
var
  Surface: TFakeFpdocSurface;
  View: TTyFpdocView;
begin
  Surface := TFakeFpdocSurface.Create;
  View := TTyFpdocView.Create(ITyFpdocSurface(Surface));
  try
    View.RenderEmpty;
    AssertEquals('an empty view renders one row', 1, View.RowCount);
    AssertEquals('the idle row names the empty document',
      'No FPDoc document is open.', View.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TFpdocViewTests.CoverageNamesTotalsAndUndocumentedSymbols;
var
  Coverage: TTyFpdocCoverage;
  Surface: TFakeFpdocSurface;
  View: TTyFpdocView;
begin
  Coverage := Default(TTyFpdocCoverage);
  Coverage.UnitName := 'refs_target';
  Coverage.TotalSymbols := 3;
  Coverage.DocumentedSymbols := 1;
  SetLength(Coverage.UndocumentedNames, 2);
  Coverage.UndocumentedNames[0] := 'TRefsTarget.Hidden';
  Coverage.UndocumentedNames[1] := 'TRefsTarget.Plain';
  Surface := TFakeFpdocSurface.Create;
  View := TTyFpdocView.Create(ITyFpdocSurface(Surface));
  try
    View.RenderCoverage(Coverage);
    AssertEquals('the totals plus two names render', 3, View.RowCount);
    AssertTrue('the totals row names the unit',
      Pos('refs_target', View.Rows[0]) > 0);
    AssertTrue('the totals row counts the documented symbols',
      Pos('1 of 3 documented', View.Rows[0]) > 0);
    AssertTrue('the first gap is named by qualified name',
      Pos('TRefsTarget.Hidden', View.Rows[1]) > 0);
    AssertTrue('the second gap is named by qualified name',
      Pos('TRefsTarget.Plain', View.Rows[2]) > 0);
  finally
    View.Free;
  end;
end;

procedure TFpdocViewTests.PreviewNamesTheNodeAndItsContent;
var
  Surface: TFakeFpdocSurface;
  View: TTyFpdocView;
begin
  Surface := TFakeFpdocSurface.Create;
  View := TTyFpdocView.Create(ITyFpdocSurface(Surface));
  try
    View.RenderPreview('TRefsTarget.Wanted', 'Does the wanted thing.');
    AssertEquals('the heading plus content render', 2, View.RowCount);
    AssertTrue('the heading names the node',
      Pos('TRefsTarget.Wanted', View.Rows[0]) > 0);
    AssertEquals('the content reaches the surface verbatim',
      'Does the wanted thing.', View.Rows[1]);
  finally
    View.Free;
  end;
end;

procedure TFpdocViewTests.EmptyPreviewRendersItsIdleLine;
var
  Surface: TFakeFpdocSurface;
  View: TTyFpdocView;
begin
  Surface := TFakeFpdocSurface.Create;
  View := TTyFpdocView.Create(ITyFpdocSurface(Surface));
  try
    View.RenderPreview('TRefsTarget.Wanted', '');
    AssertEquals('an empty preview renders one row', 1, View.RowCount);
    AssertEquals('the idle row names the missing preview',
      'No preview for that node.', View.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TFpdocViewTests.DiagnosticsNameKindNodeAndMessage;
var
  Diagnostics: TTyFpdocDiagnostics;
  Surface: TFakeFpdocSurface;
  View: TTyFpdocView;
begin
  SetLength(Diagnostics, 1);
  Diagnostics[0] := Default(TTyFpdocDiagnostic);
  Diagnostics[0].NodeName := 'TRefsTarget.Wanted';
  Diagnostics[0].Kind := fdkMissingDocumentation;
  Diagnostics[0].MessageText := 'the node has no short text';
  Surface := TFakeFpdocSurface.Create;
  View := TTyFpdocView.Create(ITyFpdocSurface(Surface));
  try
    View.RenderDiagnostics(Diagnostics);
    AssertEquals('the heading plus one diagnostic render', 2,
      View.RowCount);
    AssertTrue('the row names the diagnostic kind',
      Pos('missing-documentation', View.Rows[1]) > 0);
    AssertTrue('the row names the node',
      Pos('TRefsTarget.Wanted', View.Rows[1]) > 0);
    AssertTrue('the row carries the message',
      Pos('no short text', View.Rows[1]) > 0);
  finally
    View.Free;
  end;
end;

procedure TFpdocViewTests.NoDiagnosticsRenderTheirIdleLine;
var
  Diagnostics: TTyFpdocDiagnostics;
  Surface: TFakeFpdocSurface;
  View: TTyFpdocView;
begin
  SetLength(Diagnostics, 0);
  Surface := TFakeFpdocSurface.Create;
  View := TTyFpdocView.Create(ITyFpdocSurface(Surface));
  try
    View.RenderDiagnostics(Diagnostics);
    AssertEquals('no diagnostics render one row', 1, View.RowCount);
    AssertTrue('the idle row names the clean state',
      Pos('no diagnostics', View.Rows[0]) > 0);
  finally
    View.Free;
  end;
end;

initialization
  RegisterTest(TTemplateViewTests);
  RegisterTest(THelpViewTests);
  RegisterTest(TApiExplorerViewTests);
  RegisterTest(TFpdocViewTests);

end.
