unit test_fpdoc;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support, test_controller,
  tyfpcode.core.document, tyfpcode.core.process, tyfpcode.doc.symbolid,
  tyfpcode.doc.fpdoc;

type
  TFpdocTests = class(TTestCase)
  private
    FProcesses: TFakeProcessFactory;
    FProcessesRef: ITyProcessFactory;
    FTempDir: string;
    function DeclPath: string;
    function SampleSymbol(const AQualified, AUnitName: string): TTySymbolId;
    function SeededXml: RawByteString;
    function RaggedXml: RawByteString;
    function WriteXml(const ABytes: RawByteString): string;
    function LoadSeeded(out ADoc: TTyDocument;
      out AFpdoc: TTyFpdocDocument): string;
    function HasDiagnostic(const ADiagnostics: TTyFpdocDiagnostics;
      AKind: TTyFpdocDiagnosticKind; const ANodeName: string): Boolean;
    function HasName(const ANames: TTyFpdocNames;
      const AQualified: string): Boolean;
    function FpdocSourcePath: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SkeletonInsertsInsideTheMatchingModule;
    procedure SkeletonCreatesAModuleWhenTheUnitIsNew;
    procedure SkeletonRefusesAnExistingNodeByName;
    procedure EditPreservesNodeMappingThroughVersionedEdits;
    procedure SymbolAndNodeNavigateBothWays;
    procedure PreviewRendersTheActiveRevisionWithoutExecuting;
    procedure CoverageListsEveryUndocumentedSymbolByQualifiedName;
    procedure DiagnoseNamesOrphansDuplicatesAndBrokenLinks;
    procedure FormalBuildStreamsOutputAndNamesTheFailingNode;
    procedure FormalBuildRestartClearsPriorTranscriptAndFailures;
    procedure FormalBuildRefusesWithoutAnExecutable;
    procedure FpdocWorkflowParsesTextWithoutCodeTools;
  end;

implementation

const
  PackageId = 'pkg-refs';
  PackageVersion = '1.0.0';

function TFpdocTests.DeclPath: string;
begin
  Result := 'D:\work\refs\refs_target.pas';
end;

function TFpdocTests.SampleSymbol(const AQualified,
  AUnitName: string): TTySymbolId;
begin
  Result := Default(TTySymbolId);
  Result.QualifiedPascalName := AQualified;
  Result.SymbolKind := skProcedure;
  Result.SymbolKindName := 'Procedure';
  Result.UnitName := AUnitName;
  Result.UnitPath := 'D:\work\refs';
  Result.DeclarationPath := DeclPath;
  Result.DeclarationLine := 10;
  Result.DeclarationColumn := 14;
  Result.PackageId := PackageId;
  Result.PackageVersion := PackageVersion;
  Result.CompilerVersion := '3.2.2';
  Result.LazarusVersion := '4.8.0.0';
  Result.TargetCpu := 'x86_64';
  Result.TargetOs := 'win64';
  Result.WidgetSet := 'win32';
  Result.Locale := 'en';
end;

function TFpdocTests.SeededXml: RawByteString;
begin
  Result :=
    '<?xml version="1.0" encoding="utf-8"?>' + #10 +
    '<package name="pkg-refs">' + #10 +
    '  <module name="refs_target">' + #10 +
    '    <element name="TRefsTarget">' + #10 +
    '      <short>The target type.</short>' + #10 +
    '      <descr>Holds the wanted behavior.</descr>' + #10 +
    '    </element>' + #10 +
    '    <element name="TRefsTarget.Wanted">' + #10 +
    '      <short>Does the wanted thing.</short>' + #10 +
    '      <descr></descr>' + #10 +
    '      <seealso><link id="TRefsTarget"/></seealso>' + #10 +
    '    </element>' + #10 +
    '  </module>' + #10 +
    '</package>' + #10;
end;

function TFpdocTests.RaggedXml: RawByteString;
begin
  Result :=
    '<?xml version="1.0" encoding="utf-8"?>' + #10 +
    '<package name="pkg-refs">' + #10 +
    '  <module name="refs_target">' + #10 +
    '    <element name="TRefsTarget.Wanted">' + #10 +
    '      <short>First.</short>' + #10 +
    '      <descr></descr>' + #10 +
    '      <seealso><link id="TRefsTarget.Missing"/></seealso>' + #10 +
    '    </element>' + #10 +
    '    <element name="TRefsTarget.Wanted">' + #10 +
    '      <short>Second.</short>' + #10 +
    '      <descr></descr>' + #10 +
    '    </element>' + #10 +
    '    <element name="TOrphan.Thing">' + #10 +
    '      <short>Orphan.</short>' + #10 +
    '      <descr></descr>' + #10 +
    '    </element>' + #10 +
    '  </module>' + #10 +
    '</package>' + #10;
end;

function TFpdocTests.WriteXml(const ABytes: RawByteString): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) + 'refs_target.xml';
  WriteTestFile(Result, ABytes);
end;

function TFpdocTests.LoadSeeded(out ADoc: TTyDocument;
  out AFpdoc: TTyFpdocDocument): string;
begin
  Result := WriteXml(SeededXml);
  ADoc := TTyDocument.Load(Result);
  AFpdoc := TTyFpdocDocument.Create(ADoc);
end;

function TFpdocTests.HasDiagnostic(const ADiagnostics: TTyFpdocDiagnostics;
  AKind: TTyFpdocDiagnosticKind; const ANodeName: string): Boolean;
var
  Diagnostic: TTyFpdocDiagnostic;
begin
  for Diagnostic in ADiagnostics do
    if (Diagnostic.Kind = AKind) and
      SameText(Diagnostic.NodeName, ANodeName) then
      Exit(True);
  Result := False;
end;

function TFpdocTests.HasName(const ANames: TTyFpdocNames;
  const AQualified: string): Boolean;
var
  Name: string;
begin
  for Name in ANames do
    if SameText(Name, AQualified) then
      Exit(True);
  Result := False;
end;

function TFpdocTests.FpdocSourcePath: string;
begin
  Result := ExpandFileName(ExtractFilePath(ParamStr(0)) + '..' +
    PathDelim + 'src' + PathDelim + 'doc' + PathDelim +
    'tyfpcode.doc.fpdoc.pas');
end;

procedure TFpdocTests.SetUp;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('tyfpcode fpdoc ');
  FProcesses := TFakeProcessFactory.Create;
  FProcessesRef := FProcesses;
end;

procedure TFpdocTests.TearDown;
var
  FailedPath: string;
begin
  FProcessesRef := nil;
  FProcesses := nil;
  AssertTrue('the fpdoc test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

procedure TFpdocTests.SkeletonInsertsInsideTheMatchingModule;
var
  Doc: TTyDocument;
  Error: string;
  Fpdoc: TTyFpdocDocument;
  Node: TTyFpdocNode;
  StartVersion: QWord;
  Text: string;
begin
  LoadSeeded(Doc, Fpdoc);
  try
    Fpdoc.RegisterSymbol(SampleSymbol('TRefsTarget.Helper',
      'refs_target'));
    StartVersion := Doc.Version;
    AssertTrue('a missing node accepts a skeleton: ' + Error,
      Fpdoc.InsertSkeleton(SampleSymbol('TRefsTarget.Helper',
        'refs_target'), Error));
    AssertEquals('the error stays empty on success', '', Error);
    AssertTrue('the versioned edit bumps the document once',
      Doc.Version = StartVersion + 1);
    AssertTrue('the new node maps by qualified name',
      Fpdoc.FindNode('TRefsTarget.Helper', Node));
    AssertEquals('the new node keeps its unit', 'refs_target',
      Node.UnitName);
    Text := string(Doc.Text);
    AssertTrue('the skeleton names the node',
      Pos('<element name="TRefsTarget.Helper">', Text) > 0);
    AssertTrue('the skeleton lands inside the matching module',
      Pos('<module name="refs_target">', Text) <
      Pos('<element name="TRefsTarget.Helper">', Text));
    AssertTrue('the skeleton lands before the module closes',
      Pos('<element name="TRefsTarget.Helper">', Text) <
      Pos('</module>', Text));
    AssertTrue('the sibling short text survives the insert',
      Pos('Does the wanted thing.', Text) > 0);
    AssertEquals('the insert adds exactly one node', 3, Fpdoc.NodeCount);
  finally
    Fpdoc.Free;
    Doc.Free;
  end;
end;

procedure TFpdocTests.SkeletonCreatesAModuleWhenTheUnitIsNew;
var
  Doc: TTyDocument;
  Error: string;
  Fpdoc: TTyFpdocDocument;
  Node: TTyFpdocNode;
  Text: string;
begin
  LoadSeeded(Doc, Fpdoc);
  try
    AssertTrue('a new unit accepts a skeleton: ' + Error,
      Fpdoc.InsertSkeleton(SampleSymbol('TOtherScope.Wanted',
        'other_unit'), Error));
    AssertTrue('the new-unit node maps by qualified name',
      Fpdoc.FindNode('TOtherScope.Wanted', Node));
    AssertEquals('the new node keeps its unit', 'other_unit',
      Node.UnitName);
    Text := string(Doc.Text);
    AssertTrue('a module is created for the new unit',
      Pos('<module name="other_unit">', Text) > 0);
    AssertTrue('the package survives the module creation',
      Pos('<package name="pkg-refs">', Text) > 0);
    AssertTrue('the existing module survives the module creation',
      Pos('<module name="refs_target">', Text) > 0);
  finally
    Fpdoc.Free;
    Doc.Free;
  end;
end;

procedure TFpdocTests.SkeletonRefusesAnExistingNodeByName;
var
  Doc: TTyDocument;
  Error: string;
  Fpdoc: TTyFpdocDocument;
  StartVersion: QWord;
begin
  LoadSeeded(Doc, Fpdoc);
  try
    StartVersion := Doc.Version;
    AssertFalse('an existing node never takes a second skeleton',
      Fpdoc.InsertSkeleton(SampleSymbol('TRefsTarget.Wanted',
        'refs_target'), Error));
    AssertTrue('the refusal names the node: ' + Error,
      Pos('TRefsTarget.Wanted', Error) > 0);
    AssertTrue('the refusal names the duplicate: ' + Error,
      Pos('already exists', Error) > 0);
    AssertTrue('a refused skeleton edits nothing',
      Doc.Version = StartVersion);
    AssertEquals('a refused skeleton adds no node', 2, Fpdoc.NodeCount);
  finally
    Fpdoc.Free;
    Doc.Free;
  end;
end;

procedure TFpdocTests.EditPreservesNodeMappingThroughVersionedEdits;
var
  Doc: TTyDocument;
  Error: string;
  Fpdoc: TTyFpdocDocument;
  Node: TTyFpdocNode;
  OnDisk: RawByteString;
  StartVersion: QWord;
  Text: string;
  XmlPath: string;
begin
  XmlPath := LoadSeeded(Doc, Fpdoc);
  try
    StartVersion := Doc.Version;
    AssertTrue('the short text edits: ' + Error,
      Fpdoc.SetShortText('TRefsTarget.Wanted',
        'Does the wanted thing twice.', Error));
    AssertTrue('the description edits: ' + Error,
      Fpdoc.SetDescriptionText('TRefsTarget.Wanted', 'Longer story.',
        Error));
    AssertTrue('the errors text edits: ' + Error,
      Fpdoc.SetErrorsText('TRefsTarget.Wanted', 'Fails never.', Error));
    AssertTrue('a cross-reference appends: ' + Error,
      Fpdoc.AddSeeAlso('TRefsTarget.Wanted', 'TRefsTarget.Helper', Error));
    AssertTrue('each versioned edit bumps the document once',
      Doc.Version = StartVersion + 4);
    AssertTrue('the edited node still maps',
      Fpdoc.FindNode('TRefsTarget.Wanted', Node));
    AssertEquals('the edited short text lands', 'Does the wanted thing twice.',
      string(Node.ShortText));
    AssertEquals('the edited description lands', 'Longer story.',
      string(Node.Description));
    AssertEquals('the edited errors text lands', 'Fails never.',
      string(Node.ErrorsText));
    AssertTrue('the appended cross-reference lands',
      HasName(Node.SeeAlso, 'TRefsTarget.Helper'));
    AssertEquals('no edit invents a node', 2, Fpdoc.NodeCount);
    Text := string(Doc.Text);
    AssertTrue('the sibling node keeps its short text',
      Pos('The target type.', Text) > 0);
    AssertTrue('the sibling node keeps its description',
      Pos('Holds the wanted behavior.', Text) > 0);
    OnDisk := ReadTestFile(XmlPath);
    AssertEquals('versioned edits never touch the file until saved',
      string(SeededXml), string(OnDisk));
    AssertFalse('an unknown node never edits',
      Fpdoc.SetShortText('TRefsTarget.Missing', 'Words.', Error));
    AssertTrue('the unknown-node refusal names the node: ' + Error,
      Pos('TRefsTarget.Missing', Error) > 0);
  finally
    Fpdoc.Free;
    Doc.Free;
  end;
end;

procedure TFpdocTests.SymbolAndNodeNavigateBothWays;
var
  Doc: TTyDocument;
  Fpdoc: TTyFpdocDocument;
  Id: TTySymbolId;
  Node: TTyFpdocNode;
begin
  LoadSeeded(Doc, Fpdoc);
  try
    Fpdoc.RegisterSymbol(SampleSymbol('TRefsTarget.Wanted',
      'refs_target'));
    AssertTrue('a symbol reaches its node',
      Fpdoc.FindNode('TRefsTarget.Wanted', Node));
    AssertEquals('the node names the symbol', 'TRefsTarget.Wanted',
      Node.Name);
    AssertTrue('a node reaches its symbol',
      Fpdoc.FindSymbol('TRefsTarget.Wanted', Id));
    AssertEquals('the symbol keeps its qualified name',
      'TRefsTarget.Wanted', Id.QualifiedPascalName);
    AssertEquals('the symbol keeps its declaration line', 10,
      Id.DeclarationLine);
    AssertFalse('an undocumented name reaches no node',
      Fpdoc.FindNode('TRefsTarget.Missing', Node));
    AssertFalse('an unregistered node reaches no symbol',
      Fpdoc.FindSymbol('TOrphan.Thing', Id));
  finally
    Fpdoc.Free;
    Doc.Free;
  end;
end;

procedure TFpdocTests.PreviewRendersTheActiveRevisionWithoutExecuting;
var
  Doc: TTyDocument;
  Error: string;
  Fpdoc: TTyFpdocDocument;
  Preview: string;
begin
  LoadSeeded(Doc, Fpdoc);
  try
    AssertTrue('the description edits before preview: ' + Error,
      Fpdoc.SetDescriptionText('TRefsTarget.Wanted', 'Fresh words.',
        Error));
    AssertTrue('the preview renders: ' + Error,
      Fpdoc.RenderPreview('TRefsTarget.Wanted', Preview, Error));
    AssertTrue('the preview keeps the short text',
      Pos('Does the wanted thing.', Preview) > 0);
    AssertTrue('the preview follows the active revision, not the file',
      Pos('Fresh words.', Preview) > 0);
    AssertTrue('hostile markup edits as text: ' + Error,
      Fpdoc.SetShortText('TRefsTarget.Wanted',
        'Do not run <command run="calc.exe">Run me</command> safe tail.',
        Error));
    AssertTrue('the hostile preview still renders: ' + Error,
      Fpdoc.RenderPreview('TRefsTarget.Wanted', Preview, Error));
    AssertTrue('the hostile words survive as inert text',
      Pos('safe tail', Preview) > 0);
    AssertEquals('no hostile tag survives the preview', 0,
      Pos('<command', LowerCase(Preview)));
    AssertEquals('no tag bracket survives the preview', 0,
      Pos('<', Preview));
    AssertEquals('hostile markup never splits the node', 2,
      Fpdoc.NodeCount);
    AssertFalse('an unknown node never previews',
      Fpdoc.RenderPreview('TRefsTarget.Missing', Preview, Error));
    AssertTrue('the unknown-node refusal names the node: ' + Error,
      Pos('TRefsTarget.Missing', Error) > 0);
  finally
    Fpdoc.Free;
    Doc.Free;
  end;
end;

procedure TFpdocTests.CoverageListsEveryUndocumentedSymbolByQualifiedName;
var
  Coverage: TTyFpdocCoverage;
  Doc: TTyDocument;
  Error: string;
  Fpdoc: TTyFpdocDocument;
begin
  LoadSeeded(Doc, Fpdoc);
  try
    Fpdoc.RegisterSymbol(SampleSymbol('TRefsTarget', 'refs_target'));
    Fpdoc.RegisterSymbol(SampleSymbol('TRefsTarget.Wanted',
      'refs_target'));
    Fpdoc.RegisterSymbol(SampleSymbol('TRefsTarget.Helper',
      'refs_target'));
    AssertTrue('a missing node accepts a skeleton: ' + Error,
      Fpdoc.InsertSkeleton(SampleSymbol('TRefsTarget.Helper',
        'refs_target'), Error));
    AssertTrue('coverage runs over the unit: ' + Error,
      Fpdoc.CoverageForUnit('refs_target', Coverage, Error));
    AssertEquals('coverage names the unit', 'refs_target',
      Coverage.UnitName);
    AssertEquals('coverage counts every registered symbol', 3,
      Coverage.TotalSymbols);
    AssertEquals('coverage counts the documented symbols', 2,
      Coverage.DocumentedSymbols);
    AssertEquals('coverage lists the one undocumented symbol', 1,
      Length(Coverage.UndocumentedNames));
    AssertTrue('coverage names the undocumented symbol by qualified name',
      HasName(Coverage.UndocumentedNames, 'TRefsTarget.Helper'));
    AssertFalse('an empty unit never reports coverage',
      Fpdoc.CoverageForUnit('other_unit', Coverage, Error));
    AssertTrue('the empty-unit refusal names the unit: ' + Error,
      Pos('other_unit', Error) > 0);
  finally
    Fpdoc.Free;
    Doc.Free;
  end;
end;

procedure TFpdocTests.DiagnoseNamesOrphansDuplicatesAndBrokenLinks;
var
  Diagnostics: TTyFpdocDiagnostics;
  Doc: TTyDocument;
  Fpdoc: TTyFpdocDocument;
  XmlPath: string;
begin
  XmlPath := WriteXml(RaggedXml);
  Doc := TTyDocument.Load(XmlPath);
  Fpdoc := TTyFpdocDocument.Create(Doc);
  try
    Fpdoc.RegisterSymbol(SampleSymbol('TRefsTarget.Wanted',
      'refs_target'));
    Diagnostics := Fpdoc.Diagnose;
    AssertTrue('the duplicate mapping is reported',
      HasDiagnostic(Diagnostics, fdkDuplicateMapping,
        'TRefsTarget.Wanted'));
    AssertTrue('the orphaned element is reported',
      HasDiagnostic(Diagnostics, fdkOrphanedElement, 'TOrphan.Thing'));
    AssertTrue('the broken cross-reference is reported',
      HasDiagnostic(Diagnostics, fdkBrokenReference,
        'TRefsTarget.Wanted'));
    AssertFalse('a mapped symbol is never missing',
      HasDiagnostic(Diagnostics, fdkMissingDocumentation,
        'TRefsTarget.Wanted'));
    Fpdoc.RegisterSymbol(SampleSymbol('TRefsTarget.Helper',
      'refs_target'));
    Diagnostics := Fpdoc.Diagnose;
    AssertTrue('a registered symbol without a node is missing',
      HasDiagnostic(Diagnostics, fdkMissingDocumentation,
        'TRefsTarget.Helper'));
  finally
    Fpdoc.Free;
    Doc.Free;
  end;
end;

procedure TFpdocTests.FormalBuildStreamsOutputAndNamesTheFailingNode;
var
  Build: TTyFpdocBuild;
  Error: string;
begin
  Build := TTyFpdocBuild.Create(FProcessesRef);
  try
    AssertEquals('constructing a build spawns nothing', 0,
      FProcesses.CreatedCount);
    Build.RegisterNode('TRefsTarget.Wanted');
    AssertTrue('the explicit build action starts',
      Build.Start('fpdoc.exe', ['--package=pkg-refs',
        '--output=refs.xhtml'], FTempDir, Error));
    AssertEquals('the error stays empty on start', '', Error);
    Error := 'stale error must not survive an idempotent start';
    AssertTrue('a second start while running succeeds',
      Build.Start('fpdoc.exe', [], FTempDir, Error));
    AssertEquals('an idempotent start leaves the error empty', '', Error);
    AssertEquals('still exactly one session', 1,
      FProcesses.CreatedCount);
    AssertEquals('the formal build reaches the fpdoc tool', 'fpdoc.exe',
      FProcesses.LastRunner.Spec.Executable);
    AssertTrue('the build is running', Build.Running);
    FProcesses.LastRunner.QueueChunk(
      'refs_target.pas(10,14) Error: element "TRefsTarget.Wanted" ' +
      'has no description' + #10);
    FProcesses.LastRunner.QueueExit(1);
    Build.Poll;
    AssertTrue('the tool output streams into the transcript',
      Pos('has no description', string(Build.Transcript)) > 0);
    AssertTrue('the tool exit is observed', Build.ExitObserved);
    AssertEquals('the exit code arrives', 1, Build.ExitCode);
    AssertFalse('the build stops running', Build.Running);
    AssertEquals('one node failure is reported', 1,
      Length(Build.Failures));
    AssertEquals('the failure names the node', 'TRefsTarget.Wanted',
      Build.Failures[0].NodeName);
    AssertTrue('the failure carries the tool line',
      Pos('has no description',
        Build.Failures[0].MessageText) > 0);
  finally
    Build.Free;
  end;
end;

procedure TFpdocTests.FormalBuildRestartClearsPriorTranscriptAndFailures;
var
  Build: TTyFpdocBuild;
  Error: string;
begin
  Build := TTyFpdocBuild.Create(FProcessesRef);
  try
    Build.RegisterNode('TRefsTarget.Wanted');
    AssertTrue('the first build starts',
      Build.Start('fpdoc.exe', ['--package=pkg-refs'], FTempDir, Error));
    FProcesses.LastRunner.QueueChunk(
      'refs_target.pas(10,14) Error: element "TRefsTarget.Wanted" ' +
      'has no description' + #10);
    FProcesses.LastRunner.QueueExit(1);
    Build.Poll;
    AssertEquals('the first build reports one failure', 1,
      Length(Build.Failures));
    AssertTrue('the first transcript carries the failure',
      Pos('has no description', string(Build.Transcript)) > 0);
    AssertTrue('the first exit is observed', Build.ExitObserved);
    AssertTrue('the second build starts on the same instance',
      Build.Start('fpdoc.exe', ['--package=pkg-refs'], FTempDir,
        Error));
    AssertEquals('the error stays empty on restart', '', Error);
    AssertEquals('the restart spawns a second session', 2,
      FProcesses.CreatedCount);
    FProcesses.LastRunner.QueueChunk('all nodes documented' + #10);
    FProcesses.LastRunner.QueueExit(0);
    Build.Poll;
    AssertEquals('the restart carries only its own output',
      'all nodes documented' + #10, string(Build.Transcript));
    AssertEquals('the restart clears the prior failures', 0,
      Length(Build.Failures));
    AssertTrue('the restart observes its own exit', Build.ExitObserved);
    AssertEquals('the restart carries its own exit code', 0,
      Build.ExitCode);
  finally
    Build.Free;
  end;
end;

procedure TFpdocTests.FormalBuildRefusesWithoutAnExecutable;
var
  Build: TTyFpdocBuild;
  Error: string;
begin
  Build := TTyFpdocBuild.Create(FProcessesRef);
  try
    AssertFalse('a build without a tool never starts',
      Build.Start('', [], FTempDir, Error));
    AssertTrue('the refusal names the missing executable: ' + Error,
      Pos('no executable', Error) > 0);
    AssertEquals('a refused build spawns nothing', 0,
      FProcesses.CreatedCount);
    AssertFalse('a refused build never runs', Build.Running);
  finally
    Build.Free;
  end;
end;

procedure TFpdocTests.FpdocWorkflowParsesTextWithoutCodeTools;
var
  Lowered: string;
  Lines: TStringList;
  SourcePath: string;
begin
  SourcePath := FpdocSourcePath;
  AssertTrue('the fpdoc source exists at ' + SourcePath,
    FileExists(SourcePath));
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(SourcePath);
    Lowered := LowerCase(Lines.Text);
    AssertEquals('the fpdoc workflow names no CodeTools unit', 0,
      Pos('codetool', Lowered));
    AssertTrue('the fpdoc workflow edits through the Document Platform',
      Pos('ttydocument', Lowered) > 0);
    AssertTrue('the fpdoc workflow maps Symbol IDs',
      Pos('ttysymbolid', Lowered) > 0);
    AssertTrue('the fpdoc workflow builds through the process seam',
      Pos('ityprocessfactory', Lowered) > 0);
  finally
    Lines.Free;
  end;
end;

initialization
  RegisterTest(TFpdocTests);

end.
