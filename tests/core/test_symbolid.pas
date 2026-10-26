unit test_symbolid;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.buildcontext, tyfpcode.doc.symbolid, tyfpcode.lang.context,
  tyfpcode.lang.protocol;

type
  TSymbolIdTests = class(TTestCase)
  private
    function SampleBuildContext: TTyBuildContext;
    function SampleAnalysisContext: TTyAnalysisContext;
    function NewResolver: TTySymbolResolver;
    function DefinitionAt(const APath: string; ALine,
      AColumn: Integer): TTyLangResponse;
    function OutlineItems: TTyLangItems;
  published
    procedure CaretOnWorkspaceSymbolResolvesExactIdentity;
    procedure ContextFieldsComeFromBuildContextAnalysisContextAndLocale;
    procedure EmptyBuildTargetFallsBackToAnalysisContext;
    procedure MissingLazarusVersionDegradesToNamedPartial;
    procedure MissingPackageDegradesToNamedPartial;
    procedure EmptyDefinitionNeverGuesses;
    procedure CaretWithNoIdentifierRefuses;
    procedure OverloadedCandidatesYieldAQualifiedChoice;
    procedure OverloadIndexCountsSameNameSiblings;
    procedure UnrelatedSameTextIdentifiersStayDistinct;
    procedure DisambiguationMemoryIsContextScoped;
  end;

implementation

const
  DeclPath = 'D:\work\refs\refs_target.pas';
  PackageId = 'pkg-refs';
  PackageVersion = '1.0.0';
  PackageRoot = 'D:\work\refs';

function TSymbolIdTests.SampleBuildContext: TTyBuildContext;
begin
  Result := Default(TTyBuildContext);
  Result.ProjectPath := 'D:\work\refs\refs.lpi';
  Result.ConfigurationName := 'Debug';
  Result.Target.TargetCpu := 'x86_64';
  Result.Target.TargetOs := 'win64';
  Result.Target.WidgetSet := 'win32';
  Result.Target.SubTarget := '';
  Result.ToolchainId := 'tc-first';
  Result.ToolchainFingerprint := 'fingerprint-first';
end;

function TSymbolIdTests.SampleAnalysisContext: TTyAnalysisContext;
begin
  Result := Default(TTyAnalysisContext);
  Result.ProjectPath := 'D:\work\refs\refs.lpi';
  Result.ProjectRoot := 'D:\work\refs';
  Result.CompilerPath := 'C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe';
  Result.CompilerVersion := '3.2.2';
  Result.TargetCpu := 'x86_64';
  Result.TargetOs := 'win64';
end;

function TSymbolIdTests.NewResolver: TTySymbolResolver;
var
  BuildContext: TTyBuildContext;
  AnalysisContext: TTyAnalysisContext;
begin
  BuildContext := SampleBuildContext;
  AnalysisContext := SampleAnalysisContext;
  Result := TTySymbolResolver.Create(BuildContext, AnalysisContext,
    '4.8.0.0', 'en');
  Result.AddPackage(PackageId, PackageVersion, PackageRoot);
end;

function TSymbolIdTests.DefinitionAt(const APath: string; ALine,
  AColumn: Integer): TTyLangResponse;
begin
  Result := Default(TTyLangResponse);
  Result.Outcome := loOk;
  Result.AddItem(ExtractFileName(APath), '', APath, ALine, AColumn, 0);
end;

function TSymbolIdTests.OutlineItems: TTyLangItems;
var
  Answer: TTyLangResponse;
begin
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TRefsTarget', 'Type', DeclPath, 4, 5, 0);
  Answer.AddItem('TRefsTarget.Wanted', 'Procedure', DeclPath, 10, 14, 1);
  Result := Answer.Items;
end;

procedure TSymbolIdTests.CaretOnWorkspaceSymbolResolvesExactIdentity;
var
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  Resolver := NewResolver;
  try
    Definition := DefinitionAt(DeclPath, 10, 14);
    AssertTrue('a workspace symbol resolves',
      Resolver.Resolve('Wanted', Definition, OutlineItems, Id, Error));
    AssertEquals('the error stays empty on success', '', Error);
    AssertEquals('the qualified name comes from the outline match',
      'TRefsTarget.Wanted', Id.QualifiedPascalName);
    AssertTrue('the kind maps from the outline detail',
      Id.SymbolKind = skProcedure);
    AssertEquals('the unit name derives from the declaration file',
      'refs_target', Id.UnitName);
    AssertEquals('the declaration path is kept', DeclPath,
      Id.DeclarationPath);
    AssertEquals('the declaration line is kept', 10, Id.DeclarationLine);
    AssertEquals('the declaration column is kept', 14,
      Id.DeclarationColumn);
    AssertEquals('the package resolves from the declaration path',
      PackageId, Id.PackageId);
    AssertEquals('the package version resolves with the package',
      PackageVersion, Id.PackageVersion);
    AssertTrue('the identity is partial while worker queries are missing',
      Id.IsPartial);
    AssertTrue('the partial reason names the missing identity query',
      Pos('lrkSymbolIdentity', Id.PartialReason) > 0);
    AssertEquals('the signature stays empty without lrkSymbolIdentity',
      '', Id.Signature);
    AssertEquals('the language mode stays empty without lrkSymbolIdentity',
      '', Id.LanguageMode);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.ContextFieldsComeFromBuildContextAnalysisContextAndLocale;
var
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  Resolver := NewResolver;
  try
    Definition := DefinitionAt(DeclPath, 10, 14);
    AssertTrue('the context case resolves',
      Resolver.Resolve('Wanted', Definition, OutlineItems, Id, Error));
    AssertEquals('the compiler version comes from the analysis context',
      '3.2.2', Id.CompilerVersion);
    AssertEquals('the Lazarus version travels with the resolver',
      '4.8.0.0', Id.LazarusVersion);
    AssertEquals('the CPU comes from the build context', 'x86_64',
      Id.TargetCpu);
    AssertEquals('the OS comes from the build context', 'win64',
      Id.TargetOs);
    AssertEquals('the widget set comes from the build context', 'win32',
      Id.WidgetSet);
    AssertEquals('the locale travels with the resolver', 'en', Id.Locale);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.EmptyBuildTargetFallsBackToAnalysisContext;
var
  AnalysisContext: TTyAnalysisContext;
  BuildContext: TTyBuildContext;
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  BuildContext := SampleBuildContext;
  BuildContext.Target := Default(TTyBuildTarget);
  AnalysisContext := SampleAnalysisContext;
  AnalysisContext.TargetCpu := 'i386';
  AnalysisContext.TargetOs := 'linux';
  Resolver := TTySymbolResolver.Create(BuildContext, AnalysisContext,
    '4.8.0.0', 'en');
  try
    Definition := DefinitionAt(DeclPath, 10, 14);
    AssertTrue('the fallback case resolves',
      Resolver.Resolve('Wanted', Definition, OutlineItems, Id, Error));
    AssertEquals('an empty build target falls back to the analysis CPU',
      'i386', Id.TargetCpu);
    AssertEquals('an empty build target falls back to the analysis OS',
      'linux', Id.TargetOs);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.MissingLazarusVersionDegradesToNamedPartial;
var
  AnalysisContext: TTyAnalysisContext;
  BuildContext: TTyBuildContext;
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  BuildContext := SampleBuildContext;
  AnalysisContext := SampleAnalysisContext;
  Resolver := TTySymbolResolver.Create(BuildContext, AnalysisContext,
    '', 'en');
  try
    Resolver.AddPackage(PackageId, PackageVersion, PackageRoot);
    Definition := DefinitionAt(DeclPath, 10, 14);
    AssertTrue('an unknown Lazarus version still resolves',
      Resolver.Resolve('Wanted', Definition, OutlineItems, Id, Error));
    AssertEquals('the Lazarus version stays empty', '', Id.LazarusVersion);
    AssertTrue('the identity is partial', Id.IsPartial);
    AssertTrue('the partial reason names the missing toolchain query',
      Pos('lrkToolchainIdentity', Id.PartialReason) > 0);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.MissingPackageDegradesToNamedPartial;
var
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  Resolver := TTySymbolResolver.Create(SampleBuildContext,
    SampleAnalysisContext, '4.8.0.0', 'en');
  try
    Definition := DefinitionAt(DeclPath, 10, 14);
    AssertTrue('an unpackaged file still resolves',
      Resolver.Resolve('Wanted', Definition, OutlineItems, Id, Error));
    AssertEquals('the package id stays empty', '', Id.PackageId);
    AssertEquals('the package version stays empty', '',
      Id.PackageVersion);
    AssertTrue('the identity is partial', Id.IsPartial);
    AssertTrue('the partial reason names the missing package query',
      Pos('lrkPackageOf', Id.PartialReason) > 0);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.EmptyDefinitionNeverGuesses;
var
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  Resolver := NewResolver;
  try
    Definition := Default(TTyLangResponse);
    Definition.Outcome := loEmpty;
    AssertFalse('an empty definition never resolves',
      Resolver.Resolve('Wanted', Definition, OutlineItems, Id, Error));
    AssertEquals('no identity is fabricated', '', Id.QualifiedPascalName);
    AssertTrue('the refusal names the missing definition',
      Pos('no definition', Error) > 0);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.CaretWithNoIdentifierRefuses;
var
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  Resolver := NewResolver;
  try
    Definition := DefinitionAt(DeclPath, 10, 14);
    AssertFalse('an empty caret never resolves',
      Resolver.Resolve('', Definition, OutlineItems, Id, Error));
    AssertEquals('no identity is fabricated', '', Id.QualifiedPascalName);
    AssertTrue('the refusal names the missing identifier',
      Pos('no identifier', Error) > 0);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.OverloadedCandidatesYieldAQualifiedChoice;
var
  Answer: TTyLangResponse;
  Candidates: TTySymbolIds;
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  Resolver := NewResolver;
  try
    Definition := Default(TTyLangResponse);
    Definition.Outcome := loOk;
    Definition.AddItem('refs_target.pas', '', DeclPath, 10, 14, 0);
    Definition.AddItem('refs_target.pas', '', DeclPath, 20, 14, 0);
    Answer := Default(TTyLangResponse);
    Answer.Outcome := loOk;
    Answer.AddItem('TRefsTarget.Wanted', 'Procedure', DeclPath, 10, 14, 1);
    Answer.AddItem('TRefsTarget.Wanted', 'Procedure', DeclPath, 20, 14, 1);
    AssertTrue('overloads build candidates',
      Resolver.CandidatesFor('Wanted', Definition, Answer.Items,
        Candidates, Error));
    AssertEquals('overloads are never merged', 2, Length(Candidates));
    AssertFalse('two overloads are not the same symbol',
      Candidates[0].SameSymbol(Candidates[1]));
    AssertFalse('an unremembered overload needs a qualified choice',
      Resolver.Resolve('Wanted', Definition, Answer.Items, Id, Error));
    AssertTrue('the choice names the first declaration',
      Pos('10', Error) > 0);
    AssertTrue('the choice names the second declaration',
      Pos('20', Error) > 0);
    Resolver.RememberChoice('Wanted', PackageId, PackageVersion,
      'TRefsTarget.Wanted', DeclPath, 20, 14);
    AssertTrue('a remembered overload resolves',
      Resolver.Resolve('Wanted', Definition, Answer.Items, Id, Error));
    AssertEquals('the remembered declaration wins', 20,
      Id.DeclarationLine);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.OverloadIndexCountsSameNameSiblings;
var
  Answer: TTyLangResponse;
  Definition: TTyLangResponse;
  Error: string;
  Id: TTySymbolId;
  Resolver: TTySymbolResolver;
begin
  Resolver := NewResolver;
  try
    Definition := DefinitionAt(DeclPath, 10, 14);
    Answer := Default(TTyLangResponse);
    Answer.Outcome := loOk;
    Answer.AddItem('TRefsTarget.Wanted', 'Procedure', DeclPath, 10, 14, 1);
    Answer.AddItem('TRefsTarget.Wanted', 'Procedure', DeclPath, 20, 14, 1);
    AssertTrue('the defined overload resolves',
      Resolver.Resolve('Wanted', Definition, Answer.Items, Id, Error));
    AssertEquals('siblings are counted', 2, Id.OverloadCount);
    AssertEquals('the defined sibling keeps its index', 0,
      Id.OverloadIndex);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.UnrelatedSameTextIdentifiersStayDistinct;
var
  Answer: TTyLangResponse;
  Candidates: TTySymbolIds;
  Definition: TTyLangResponse;
  Error: string;
  OtherPath: string;
  Resolver: TTySymbolResolver;
begin
  OtherPath := 'D:\work\other\other_unit.pas';
  Definition := Default(TTyLangResponse);
  Definition.Outcome := loOk;
  Definition.AddItem('refs_target.pas', '', DeclPath, 10, 14, 0);
  Definition.AddItem('other_unit.pas', '', OtherPath, 5, 8, 0);
  Answer := Default(TTyLangResponse);
  Answer.Outcome := loOk;
  Answer.AddItem('TRefsTarget.Wanted', 'Procedure', DeclPath, 10, 14, 1);
  Answer.AddItem('TOtherScope.Wanted', 'Function', OtherPath, 5, 8, 0);
  Resolver := NewResolver;
  try
    Resolver.AddPackage('pkg-other', '2.0.0', 'D:\work\other');
    AssertTrue('same-text targets build candidates',
      Resolver.CandidatesFor('Wanted', Definition, Answer.Items,
        Candidates, Error));
    AssertEquals('same-text targets are never merged', 2,
      Length(Candidates));
    AssertFalse('different qualified names stay distinct',
      Candidates[0].SameSymbol(Candidates[1]));
    AssertFalse('different qualified names stay distinct in reverse',
      Candidates[1].SameSymbol(Candidates[0]));
    AssertEquals('the first unit is kept', 'refs_target',
      Candidates[0].UnitName);
    AssertEquals('the second unit is kept', 'other_unit',
      Candidates[1].UnitName);
  finally
    Resolver.Free;
  end;
end;

procedure TSymbolIdTests.DisambiguationMemoryIsContextScoped;
var
  DeclarationPath: string;
  DeclarationLine, DeclarationColumn: Integer;
  QualifiedName: string;
  Resolver: TTySymbolResolver;
begin
  Resolver := NewResolver;
  try
    Resolver.RememberChoice('Wanted', PackageId, PackageVersion,
      'TRefsTarget.Wanted', DeclPath, 20, 14);
    AssertEquals('one choice is remembered', 1, Resolver.RecallCount);
    AssertTrue('the same context recalls',
      Resolver.TryRecall('Wanted', PackageId, PackageVersion,
        QualifiedName, DeclarationPath, DeclarationLine,
        DeclarationColumn));
    AssertEquals('the recalled name matches', 'TRefsTarget.Wanted',
      QualifiedName);
    AssertEquals('the recalled line matches', 20, DeclarationLine);
    AssertFalse('a different package never recalls',
      Resolver.TryRecall('Wanted', 'pkg-other', PackageVersion,
        QualifiedName, DeclarationPath, DeclarationLine,
        DeclarationColumn));
    AssertFalse('a different version never recalls',
      Resolver.TryRecall('Wanted', PackageId, '2.0.0', QualifiedName,
        DeclarationPath, DeclarationLine, DeclarationColumn));
    AssertFalse('a different keyword never recalls',
      Resolver.TryRecall('Other', PackageId, PackageVersion,
        QualifiedName, DeclarationPath, DeclarationLine,
        DeclarationColumn));
  finally
    Resolver.Free;
  end;
end;

initialization
  RegisterTest(TSymbolIdTests);

end.

