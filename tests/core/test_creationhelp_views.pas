unit test_creationhelp_views;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.document, tyfpcode.build.diagnostics,
  tyfpcode.create.manifest, tyfpcode.create.plan, tyfpcode.create.snippet,
  tyfpcode.doc.symbolid, tyfpcode.doc.sources, tyfpcode.doc.help,
  tyfpcode.doc.explorer, tyfpcode.doc.fpdoc,
  tyfpcode.ui.templateview, tyfpcode.ui.helpview,
  tyfpcode.ui.apiexplorerview, tyfpcode.ui.fpdocview;

type
  TFakeTemplateSurface = class(TInterfacedObject, ITyTemplateSurface)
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
    FRoot: string;
    function DocPath: string;
    function NewCatalog: TTyTemplateCatalog;
    function NewManifest(const ATemplateId, ADisplayName: string
      ): TTyTemplateManifest;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EmptyCatalogRendersItsEmptyLine;
    procedure CatalogListsEveryManifestWithSourceAndState;
    procedure CatalogNamesConflictsAndThePinnedId;
    procedure PlanPreviewNamesTreeConflictsAndPostActions;
    procedure NilPlanRendersItsIdleLine;
    procedure IdleSnippetRendersItsIdleLine;
    procedure ActiveSnippetNamesItsPlaceholder;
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

constructor TFakeTemplateSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeTemplateSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeTemplateSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeTemplateSurface.BeginUpdate;
begin
end;

procedure TFakeTemplateSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeTemplateSurface.EndUpdate;
begin
end;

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

procedure TTemplateViewTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-templateview ');
end;

procedure TTemplateViewTests.TearDown;
var
  FailedPath: string;
begin
  if FRoot <> '' then
  begin
    AssertTrue('the template view test tree is removed: ' + FailedPath,
      RemoveTestTree(FRoot, GetTickCount64 + 15000, FailedPath));
    FRoot := '';
  end;
  inherited TearDown;
end;

function TTemplateViewTests.DocPath: string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + 'demo.pas';
end;

function TTemplateViewTests.NewCatalog: TTyTemplateCatalog;
begin
  Result := TTyTemplateCatalog.Create;
end;

function TTemplateViewTests.NewManifest(const ATemplateId,
  ADisplayName: string): TTyTemplateManifest;
begin
  Result := TTyTemplateManifest.Create(ATemplateId, ADisplayName,
    TemplateSourceBuiltin, '1.0.0', takProject);
end;

procedure TTemplateViewTests.EmptyCatalogRendersItsEmptyLine;
var
  Catalog: TTyTemplateCatalog;
  Surface: TFakeTemplateSurface;
  View: TTyTemplateView;
begin
  Catalog := NewCatalog;
  Surface := TFakeTemplateSurface.Create;
  View := TTyTemplateView.Create(ITyTemplateSurface(Surface));
  try
    View.RenderCatalog(Catalog);
    AssertEquals('an empty catalog renders one row', 1, View.RowCount);
    AssertEquals('the empty row names the catalog state',
      'Templates - no template is registered.', View.Rows[0]);
  finally
    View.Free;
    Catalog.Free;
  end;
end;

procedure TTemplateViewTests.CatalogListsEveryManifestWithSourceAndState;
var
  Catalog: TTyTemplateCatalog;
  Surface: TFakeTemplateSurface;
  View: TTyTemplateView;
begin
  Catalog := NewCatalog;
  Surface := TFakeTemplateSurface.Create;
  View := TTyTemplateView.Create(ITyTemplateSurface(Surface));
  try
    Catalog.Register(NewManifest('tpl.console', 'Console Project'));
    Catalog.Register(NewManifest('tpl.empty', 'Empty Project'));
    Catalog.Manifests[1].SetUnavailableReason('the Designer Host is missing');
    View.RenderCatalog(Catalog);
    AssertEquals('the heading plus two manifests render', 3, View.RowCount);
    AssertTrue('the heading counts the catalog',
      Pos('2 available', View.Rows[0]) > 0);
    AssertTrue('the first row names the stable id',
      Pos('tpl.console', View.Rows[1]) > 0);
    AssertTrue('the second row names the refusal',
      Pos('the Designer Host is missing', View.Rows[2]) > 0);
  finally
    View.Free;
    Catalog.Free;
  end;
end;

procedure TTemplateViewTests.CatalogNamesConflictsAndThePinnedId;
var
  Catalog: TTyTemplateCatalog;
  Surface: TFakeTemplateSurface;
  View: TTyTemplateView;
begin
  Catalog := NewCatalog;
  Surface := TFakeTemplateSurface.Create;
  View := TTyTemplateView.Create(ITyTemplateSurface(Surface));
  try
    Catalog.Register(NewManifest('tpl.console.a', 'Console Project'));
    Catalog.Register(NewManifest('tpl.console.b', 'Console Project'));
    Catalog.Pin('tpl.console.a');
    View.RenderCatalog(Catalog);
    AssertTrue('the conflict stays visible',
      Pos('conflict: Console Project',
        Surface.Rows.Text) > 0);
    AssertTrue('the pinned stable id renders',
      Pos('pinned: tpl.console.a', Surface.Rows.Text) > 0);
  finally
    View.Free;
    Catalog.Free;
  end;
end;

procedure TTemplateViewTests.PlanPreviewNamesTreeConflictsAndPostActions;
var
  Plan: TTyGenerationPlan;
  Surface: TFakeTemplateSurface;
  View: TTyTemplateView;
begin
  Plan := TTyGenerationPlan.Create('tpl.console', '1.0.0',
    TemplateSourceBuiltin);
  Surface := TFakeTemplateSurface.Create;
  View := TTyTemplateView.Create(ITyTemplateSurface(Surface));
  try
    Plan.AddDirectory('src');
    Plan.AddTextFile('src' + PathDelim + 'main.pas',
      PlanTextEncodingUtf8, PlanLineEndingCrlf, 'unit main;'#13#10);
    Plan.AddConflict('main.pas', 'silent-overwrite', 'differs on disk', '');
    Plan.AddPostAction(PostActionOpenDocument, 'src/main.pas');
    Plan.Resolve;
    View.RenderPlan(Plan);
    AssertTrue('the preview names the template line',
      Pos('tpl.console', Surface.Rows.Text) > 0);
    AssertTrue('the preview names the created directory',
      Pos('create-dir src', Surface.Rows.Text) > 0);
    AssertTrue('the preview names the created file',
      Pos('create-file', Surface.Rows.Text) > 0);
    AssertTrue('the preview names the conflict',
      Pos('conflict main.pas', Surface.Rows.Text) > 0);
    AssertTrue('the preview names the post action',
      Pos('post-action OpenDocument', Surface.Rows.Text) > 0);
  finally
    View.Free;
    Plan.Free;
  end;
end;

procedure TTemplateViewTests.NilPlanRendersItsIdleLine;
var
  Surface: TFakeTemplateSurface;
  View: TTyTemplateView;
begin
  Surface := TFakeTemplateSurface.Create;
  View := TTyTemplateView.Create(ITyTemplateSurface(Surface));
  try
    View.RenderPlan(nil);
    AssertEquals('a missing plan renders one row', 1, View.RowCount);
    AssertEquals('the idle row names the missing plan',
      'No plan preview: select a template and build a plan.',
      View.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TTemplateViewTests.IdleSnippetRendersItsIdleLine;
var
  Surface: TFakeTemplateSurface;
  View: TTyTemplateView;
begin
  Surface := TFakeTemplateSurface.Create;
  View := TTyTemplateView.Create(ITyTemplateSurface(Surface));
  try
    View.RenderSnippet(nil);
    AssertEquals('a missing session renders one row', 1, View.RowCount);
    AssertEquals('the idle row names the missing session',
      'Snippet - no active session.', View.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TTemplateViewTests.ActiveSnippetNamesItsPlaceholder;
var
  Doc: TTyDocument;
  Error: string;
  Session: TTySnippetSession;
  Surface: TFakeTemplateSurface;
  View: TTyTemplateView;
begin
  WriteTestFile(DocPath, 'program demo;'#10'begin'#10'end.'#10);
  Doc := TTyDocument.Load(DocPath);
  Surface := TFakeTemplateSurface.Create;
  View := TTyTemplateView.Create(ITyTemplateSurface(Surface));
  try
    Session := TTySnippetSession.Create(Doc, Length(Doc.Text) + 1,
      'WriteLn(${1:hi});');
    try
      AssertTrue('the tabbed body expands', Session.Expand(Error));
      AssertTrue('the tabbed body stays active', Session.IsActive);
      View.RenderSnippet(Session);
      AssertEquals('an active session renders one row', 1, View.RowCount);
      AssertTrue('the row names the active placeholder',
        Pos('placeholder 1 of 1', View.Rows[0]) > 0);
    finally
      Session.Free;
    end;
  finally
    View.Free;
    Doc.Free;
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
      'Help - no help session is open.', View.Rows[0]);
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
      'API Explorer - no symbol graph is loaded.', View.Rows[0]);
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
      'FPDoc - no FPDoc document is open.', View.Rows[0]);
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
      'FPDoc - no preview for that node.', View.Rows[0]);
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
