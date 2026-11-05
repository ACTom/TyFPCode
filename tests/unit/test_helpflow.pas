unit test_helpflow;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.doc.symbolid, tyfpcode.doc.sources, tyfpcode.doc.help,
  tyfpcode.build.diagnostics;

type
  THelpFlowTests = class(TTestCase)
  private
    function SampleSymbol(const AQualified, APackageId,
      APackageVersion: string): TTySymbolId;
    function WorkspaceSource: TTyDocSource;
    function CachedSource: TTyDocSource;
    function OnlineSource: TTyDocSource;
    function FallbackSource: TTyDocSource;
    function NewChain: TTyDocChain;
    function WorkspaceContent: string;
    function CachedContent: string;
    function HostileContent: string;
  published
    procedure UniqueResultOpensDirectly;
    procedure AmbiguousSourcesShowAQualifiedChoiceThenChoose;
    procedure EmptyFallsBackThroughTheChainInOrder;
    procedure CandidateAmbiguityNeedsAQualifiedChoice;
    procedure DiagnosticStableCodePrefersCodeWithToolchainVersion;
    procedure DiagnosticLegacyTextFallsBackToNormalizedMatcher;
    procedure DiagnosticFullyUnknownTextDegradesGracefully;
    procedure DiagnosticUnknownCodeStillTriesTheNormalizer;
    procedure ViewerExecutesNothingHostileContentRendersInert;
    procedure DeclarationFallbackOpenCarriesAFallbackReason;
    procedure RankedSourcesFollowTheChainPriority;
  end;

implementation

const
  DeclPath = 'D:\work\refs\refs_target.pas';
  OtherPath = 'D:\work\other\other_unit.pas';
  QualifiedName = 'TRefsTarget.Wanted';

function THelpFlowTests.SampleSymbol(const AQualified, APackageId,
  APackageVersion: string): TTySymbolId;
begin
  Result := Default(TTySymbolId);
  Result.QualifiedPascalName := AQualified;
  Result.SymbolKind := skProcedure;
  Result.SymbolKindName := 'Procedure';
  Result.UnitName := 'refs_target';
  Result.UnitPath := 'D:\work\refs';
  Result.DeclarationPath := DeclPath;
  Result.DeclarationLine := 10;
  Result.DeclarationColumn := 14;
  Result.PackageId := APackageId;
  Result.PackageVersion := APackageVersion;
  Result.CompilerVersion := '3.2.2';
  Result.LazarusVersion := '4.8.0.0';
  Result.TargetCpu := 'x86_64';
  Result.TargetOs := 'win64';
  Result.WidgetSet := 'win32';
  Result.Locale := 'en';
end;

function THelpFlowTests.WorkspaceSource: TTyDocSource;
begin
  Result := NewDocSource('src-workspace', 'D:\work\refs\docs',
    '1.0.0', dtWorkspace, dfFpdocXml);
end;

function THelpFlowTests.CachedSource: TTyDocSource;
begin
  Result := NewDocSource('src-rtl-cached', 'C:\lazarus\docs\chm\rtl.chm',
    '3.2.2', dtCachedOfficial, dfChm);
end;

function THelpFlowTests.OnlineSource: TTyDocSource;
begin
  Result := NewDocSource('src-rtl-online',
    'https://docs.tyfpcode.example/rtl', '3.2.2', dtOnlineExact,
    dfHtml);
  MarkSourceNotFetched(Result);
end;

function THelpFlowTests.FallbackSource: TTyDocSource;
begin
  Result := NewDocSource('src-declaration', '', '', dtDeclarationFallback,
    dfDeclaration);
end;

function THelpFlowTests.NewChain: TTyDocChain;
begin
  Result := TTyDocChain.Create;
  Result.Register(FallbackSource);
  Result.Register(OnlineSource);
  Result.Register(CachedSource);
  Result.Register(WorkspaceSource);
end;

function THelpFlowTests.WorkspaceContent: string;
begin
  Result := '<element name="TRefsTarget.Wanted">' +
    '<short>Does the wanted thing.</short></element>';
end;

function THelpFlowTests.CachedContent: string;
begin
  Result := '<html><head><title>TRefsTarget.Wanted</title></head>' +
    '<body><h1>TRefsTarget.Wanted</h1><p>Cached description.</p>' +
    '</body></html>';
end;

function THelpFlowTests.HostileContent: string;
begin
  Result := '<process command="calc.exe">Do not run</process>' +
    '<script>alert(1)</script><p>Safe text.</p>';
end;

procedure THelpFlowTests.UniqueResultOpensDirectly;
var
  Chain: TTyDocChain;
  Error: string;
  Session: TTyHelpSession;
  Symbol: TTySymbolId;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  try
    Symbol := SampleSymbol(QualifiedName, 'pkg-refs', '1.0.0');
    Session.RegisterContent(WorkspaceSource, QualifiedName,
      WorkspaceContent);
    AssertTrue('a unique documented source opens',
      Session.OpenSymbol(Symbol, Chain, Error));
    AssertEquals('the error stays empty on success', '', Error);
    AssertTrue('the viewer holds an open document', Session.HasActive);
    AssertFalse('a direct open raises no choice', Session.HasChoice);
    AssertEquals('the workspace source opens', 'src-workspace',
      Session.Active.Source.SourceId);
    AssertEquals('the symbol name travels with the viewer', QualifiedName,
      Session.Active.SymbolName);
    AssertEquals('the title names the symbol', QualifiedName,
      Session.Active.Title);
    AssertEquals('the source version is shown', '1.0.0',
      Session.Active.Source.Version);
    AssertEquals('an exact version match warns nothing', '',
      Session.Active.MismatchWarning);
    AssertTrue('the viewer names the target CPU',
      Pos('x86_64', Session.Active.TargetApplicability) > 0);
    AssertTrue('the viewer names the target OS',
      Pos('win64', Session.Active.TargetApplicability) > 0);
    AssertTrue('the viewer names the toolchain version',
      Pos('3.2.2', Session.Active.TargetApplicability) > 0);
    AssertEquals('a direct open carries no fallback reason', '',
      Session.Active.FallbackReason);
    AssertTrue('the rendered text keeps its meaning',
      Pos('Does the wanted thing', Session.Active.RenderedContent) > 0);
    AssertEquals('the rendered text keeps no tags', 0,
      Pos('<element', Session.Active.RenderedContent));
  finally
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpFlowTests.AmbiguousSourcesShowAQualifiedChoiceThenChoose;
var
  Chain: TTyDocChain;
  Error: string;
  Session: TTyHelpSession;
  Symbol: TTySymbolId;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  try
    Symbol := SampleSymbol(QualifiedName, 'pkg-refs', '1.0.0');
    Session.RegisterContent(WorkspaceSource, QualifiedName,
      WorkspaceContent);
    Session.RegisterContent(CachedSource, QualifiedName, CachedContent);
    AssertFalse('two documented sources never open silently',
      Session.OpenSymbol(Symbol, Chain, Error));
    AssertTrue('the viewer opens nothing while ambiguous',
      not Session.HasActive);
    AssertTrue('ambiguity raises a choice', Session.HasChoice);
    AssertTrue('the choice names the workspace source',
      Pos('src-workspace', Session.ChoiceText) > 0);
    AssertTrue('the choice names the cached source',
      Pos('src-rtl-cached', Session.ChoiceText) > 0);
    AssertFalse('an unknown choice never opens',
      Session.ChooseSource('src-unknown', Error));
    AssertTrue('the viewer still opens nothing',
      not Session.HasActive);
    AssertTrue('the chosen source opens',
      Session.ChooseSource('src-rtl-cached', Error));
    AssertEquals('the choice error stays empty on success', '', Error);
    AssertTrue('the viewer holds the chosen document',
      Session.HasActive);
    AssertEquals('the cached source is active', 'src-rtl-cached',
      Session.Active.Source.SourceId);
    AssertTrue('a version mismatch warns on the chosen source',
      Pos('3.2.2', Session.Active.MismatchWarning) > 0);
    AssertTrue('the viewer switches among valid sources',
      Session.SwitchTo('src-workspace', Error));
    AssertEquals('the workspace source is active after switching',
      'src-workspace', Session.Active.Source.SourceId);
    AssertFalse('switching to an undocumented source refuses',
      Session.SwitchTo('src-declaration', Error));
    AssertTrue('the refusal names the source',
      Pos('src-declaration', Error) > 0);
  finally
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpFlowTests.EmptyFallsBackThroughTheChainInOrder;
var
  Chain: TTyDocChain;
  Error: string;
  Session: TTyHelpSession;
  Symbol: TTySymbolId;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  try
    Symbol := SampleSymbol(QualifiedName, 'pkg-refs', '1.0.0');
    Session.RegisterContent(WorkspaceSource, 'TSomeOther.Thing',
      WorkspaceContent);
    AssertFalse('an undocumented symbol never opens',
      Session.OpenSymbol(Symbol, Chain, Error));
    AssertTrue('the viewer opens nothing without documentation',
      not Session.HasActive);
    AssertTrue('the fallback offers the declaration',
      hfDeclaration in Session.Fallbacks);
    AssertTrue('the fallback offers the source',
      hfSource in Session.Fallbacks);
    AssertTrue('the fallback offers inherited members',
      hfInheritedMembers in Session.Fallbacks);
    AssertTrue('the fallback offers related API',
      hfRelatedApi in Session.Fallbacks);
    AssertTrue('the fallback offers text search',
      hfTextSearch in Session.Fallbacks);
    AssertEquals('the fallback walks every ranked source', 4,
      Length(Session.FallbackSources));
    AssertEquals('workspace ranks first in the fallback',
      'src-workspace', Session.FallbackSources[0].SourceId);
    AssertEquals('cached official ranks second in the fallback',
      'src-rtl-cached', Session.FallbackSources[1].SourceId);
    AssertEquals('not-fetched online keeps its fallback position',
      'src-rtl-online', Session.FallbackSources[2].SourceId);
    AssertEquals('declaration fallback ranks last', 'src-declaration',
      Session.FallbackSources[3].SourceId);
    AssertTrue('the refusal names the fallback',
      Pos('fallback', Error) > 0);
    AssertTrue('the refusal names text search',
      Pos('text-search', Error) > 0);
    AssertTrue('the fallback reason names the chain order',
      Pos('chain order', Session.FallbackReason) > 0);
  finally
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpFlowTests.CandidateAmbiguityNeedsAQualifiedChoice;
var
  Candidates: TTySymbolIds;
  Chain: TTyDocChain;
  Error: string;
  Session: TTyHelpSession;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  try
    SetLength(Candidates, 2);
    Candidates[0] := SampleSymbol(QualifiedName, 'pkg-refs', '1.0.0');
    Candidates[1] := SampleSymbol('TOtherScope.Wanted', 'pkg-other',
      '2.0.0');
    Candidates[1].DeclarationPath := OtherPath;
    Candidates[1].DeclarationLine := 5;
    Candidates[1].DeclarationColumn := 8;
    Candidates[1].UnitName := 'other_unit';
    AssertFalse('two candidate symbols need a choice',
      Session.OpenCandidates('Wanted', Candidates, Chain, Error));
    AssertTrue('the viewer opens nothing while choosing',
      not Session.HasActive);
    AssertTrue('the choice names the first candidate',
      Pos('TRefsTarget.Wanted', Session.ChoiceText) > 0);
    AssertTrue('the choice names the second candidate',
      Pos('TOtherScope.Wanted', Session.ChoiceText) > 0);
    Session.RegisterContent(WorkspaceSource, QualifiedName,
      WorkspaceContent);
    AssertTrue('the chosen candidate opens',
      Session.OpenSymbol(Candidates[0], Chain, Error));
    AssertEquals('the chosen symbol is active', QualifiedName,
      Session.Active.SymbolName);
  finally
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpFlowTests.DiagnosticStableCodePrefersCodeWithToolchainVersion;
var
  Diagnostic: TCompilerDiagnostic;
  Error: string;
  Explain: TTyDiagnosticHelp;
  Line: string;
  Session: TTyHelpSession;
begin
  Line := 'unit1.pas(10,14) Error: (E2003) Undeclared identifier "Foo"';
  AssertTrue('the stable-code line parses',
    TCompilerDiagnosticParser.TryParse(Line, Diagnostic));
  Session := TTyHelpSession.Create;
  try
    Explain := Session.ExplainDiagnostic(Diagnostic, '3.2.2');
    AssertTrue('a stable code explains', Explain.HasHelp);
    AssertTrue('the stable code wins',
      Explain.Basis = dbStableCode);
    AssertTrue('the basis names the code',
      Pos('E2003', Explain.BasisDetail) > 0);
    AssertTrue('the basis names the toolchain version',
      Pos('3.2.2', Explain.BasisDetail) > 0);
    AssertTrue('the basis names its kind',
      Pos('stable-code', Explain.BasisDetail) > 0);
    AssertTrue('an explanation is offered', Explain.Explanation <> '');
    AssertEquals('the original text stays byte-identical',
      Diagnostic.RawLine, Explain.OriginalText);
    AssertEquals('the error text is untouched', Line,
      Explain.OriginalText);
    Error := Explain.OriginalText;
    AssertEquals('the original text survives a second read', Line, Error);
  finally
    Session.Free;
  end;
end;

procedure THelpFlowTests.DiagnosticLegacyTextFallsBackToNormalizedMatcher;
var
  Diagnostic: TCompilerDiagnostic;
  Explain: TTyDiagnosticHelp;
  Line: string;
begin
  Line := 'unit1.pas(10,14) Error: Identifier not found "Foo"';
  AssertTrue('the legacy line parses',
    TCompilerDiagnosticParser.TryParse(Line, Diagnostic));
  Explain := ExplainDiagnosticHelp(Diagnostic, '3.2.2');
  AssertTrue('legacy text still explains', Explain.HasHelp);
  AssertTrue('the normalized matcher answers',
    Explain.Basis = dbNormalizedMatch);
  AssertTrue('the basis shows its kind',
    Pos('normalized', Explain.BasisDetail) > 0);
  AssertTrue('the basis shows the normalized text',
    Pos('identifier not found', Explain.BasisDetail) > 0);
  AssertTrue('the basis stays version-aware',
    Pos('3.2.2', Explain.BasisDetail) > 0);
  AssertTrue('an explanation is offered', Explain.Explanation <> '');
  AssertEquals('the original text stays byte-identical',
    Diagnostic.RawLine, Explain.OriginalText);
  AssertEquals('the compiler text is never rewritten', Line,
    Explain.OriginalText);
end;

procedure THelpFlowTests.DiagnosticFullyUnknownTextDegradesGracefully;
var
  Diagnostic: TCompilerDiagnostic;
  Explain: TTyDiagnosticHelp;
  Line: string;
begin
  Line := 'unit1.pas(10,14) Error: (E9999) Quux overflow in the flux capacitor';
  AssertTrue('the unknown line parses',
    TCompilerDiagnosticParser.TryParse(Line, Diagnostic));
  Explain := ExplainDiagnosticHelp(Diagnostic, '3.2.2');
  AssertFalse('fully unknown text offers no help', Explain.HasHelp);
  AssertTrue('the basis is none',
    Explain.Basis = dbNone);
  AssertTrue('the basis names the stable-code attempt',
    Pos('stable code', Explain.BasisDetail) > 0);
  AssertTrue('the basis names the normalized attempt',
    Pos('normalized', Explain.BasisDetail) > 0);
  AssertTrue('the basis stays version-aware',
    Pos('3.2.2', Explain.BasisDetail) > 0);
  AssertEquals('the explanation stays empty', '', Explain.Explanation);
  AssertEquals('the original text stays byte-identical',
    Diagnostic.RawLine, Explain.OriginalText);
  AssertEquals('the compiler text is never rewritten', Line,
    Explain.OriginalText);
end;

procedure THelpFlowTests.DiagnosticUnknownCodeStillTriesTheNormalizer;
var
  Diagnostic: TCompilerDiagnostic;
  Explain: TTyDiagnosticHelp;
  Line: string;
begin
  Line := 'unit1.pas(10,14) Error: (E9999) Identifier not found "Bar"';
  AssertTrue('the unknown-code line parses',
    TCompilerDiagnosticParser.TryParse(Line, Diagnostic));
  Explain := ExplainDiagnosticHelp(Diagnostic, '3.2.2');
  AssertTrue('a matchable message still explains', Explain.HasHelp);
  AssertTrue('the normalizer answers before none',
    Explain.Basis = dbNormalizedMatch);
  AssertTrue('the basis shows the normalized text',
    Pos('identifier not found', Explain.BasisDetail) > 0);
  AssertTrue('the basis stays version-aware',
    Pos('3.2.2', Explain.BasisDetail) > 0);
  AssertEquals('the original text stays byte-identical',
    Diagnostic.RawLine, Explain.OriginalText);
end;

procedure THelpFlowTests.ViewerExecutesNothingHostileContentRendersInert;
var
  Chain: TTyDocChain;
  Error: string;
  Rendered: string;
  Session: TTyHelpSession;
  Symbol: TTySymbolId;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  try
    Symbol := SampleSymbol(QualifiedName, 'pkg-refs', '1.0.0');
    Session.RegisterContent(WorkspaceSource, QualifiedName,
      HostileContent);
    AssertTrue('hostile content still opens',
      Session.OpenSymbol(Symbol, Chain, Error));
    Rendered := Session.Active.RenderedContent;
    AssertTrue('the human text survives',
      Pos('Do not run', Rendered) > 0);
    AssertTrue('the safe text survives',
      Pos('Safe text.', Rendered) > 0);
    AssertEquals('no process directive survives', 0,
      Pos('<process', LowerCase(Rendered)));
    AssertEquals('no script tag survives', 0,
      Pos('<script', LowerCase(Rendered)));
    AssertEquals('no tag bracket survives', 0, Pos('<', Rendered));
    AssertEquals('the hostile open passes through the renderer', 1,
      Session.ContentRenders);
    Rendered := Session.RenderForDisplay(
      '<command run="calc.exe">Run me</command>');
    AssertEquals('a direct render passes through the renderer', 2,
      Session.ContentRenders);
    AssertTrue('a direct render keeps the words',
      Pos('Run me', Rendered) > 0);
    AssertEquals('a direct render keeps no directive', 0,
      Pos('<command', LowerCase(Rendered)));
  finally
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpFlowTests.DeclarationFallbackOpenCarriesAFallbackReason;
var
  Chain: TTyDocChain;
  Error: string;
  Session: TTyHelpSession;
  Symbol: TTySymbolId;
begin
  Chain := NewChain;
  Session := TTyHelpSession.Create;
  try
    Symbol := SampleSymbol(QualifiedName, 'pkg-refs', '1.0.0');
    Session.RegisterContent(FallbackSource, QualifiedName,
      'Declared in refs_target.pas at line 10.');
    AssertTrue('the declaration fallback opens',
      Session.OpenSymbol(Symbol, Chain, Error));
    AssertEquals('the error stays empty on success', '', Error);
    AssertTrue('the viewer holds the fallback document',
      Session.HasActive);
    AssertEquals('the declaration source is active', 'src-declaration',
      Session.Active.Source.SourceId);
    AssertTrue('the fallback reason is shown',
      Session.Active.FallbackReason <> '');
    AssertTrue('the fallback reason names the declaration fallback',
      Pos('Declaration fallback', Session.Active.FallbackReason) > 0);
  finally
    Session.Free;
    Chain.Free;
  end;
end;

procedure THelpFlowTests.RankedSourcesFollowTheChainPriority;
var
  Chain: TTyDocChain;
  Query: TTyHelpQuery;
  Ranked: TTyDocSources;
  Symbol: TTySymbolId;
begin
  Chain := NewChain;
  Query := TTyHelpQuery.Create;
  try
    Symbol := SampleSymbol(QualifiedName, 'pkg-refs', '1.0.0');
    Ranked := Query.RankedSources(Symbol, Chain);
    AssertEquals('every registered source stays ranked', 4,
      Length(Ranked));
    AssertEquals('workspace ranks first', 'src-workspace',
      Ranked[0].SourceId);
    AssertEquals('cached official ranks second', 'src-rtl-cached',
      Ranked[1].SourceId);
    AssertEquals('not-fetched online keeps its position',
      'src-rtl-online', Ranked[2].SourceId);
    AssertEquals('declaration fallback ranks last', 'src-declaration',
      Ranked[3].SourceId);
    AssertEquals('a packaged symbol wants its package version', '1.0.0',
      Query.WantedVersionFor(Symbol));
    Symbol.PackageId := '';
    Symbol.PackageVersion := '';
    AssertEquals('an unpackaged symbol wants the compiler version',
      '3.2.2', Query.WantedVersionFor(Symbol));
  finally
    Query.Free;
    Chain.Free;
  end;
end;

initialization
  RegisterTest(THelpFlowTests);

end.
