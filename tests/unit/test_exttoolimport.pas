unit test_exttoolimport;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.term.import;

type
  TExtToolImportTests = class(TTestCase)
  private
    function ToolElement(const ATitle, AInner: string): string;
  published
    procedure FullFieldMappingImportsEveryField;
    procedure TitleLeafSurvivesIntoDisplayTitle;
    procedure ScannerMappingKeepsKnownTokensAndReviewsUnknown;
    procedure MacroReferenceImportsVerbatimAndReviews;
    procedure LegacyFlagsMapToScanners;
    procedure MalformedDocumentRefusesWithZeroTools;
    procedure MissingCountLoadsEmpty;
  end;

implementation

function TExtToolImportTests.ToolElement(const ATitle,
  AInner: string): string;
begin
  Result := '  <Tool1>' + LineEnding +
    '    <Title><Value Value="' + ATitle + '"/></Title>' + LineEnding +
    AInner +
    '  </Tool1>' + LineEnding;
end;

procedure TExtToolImportTests.FullFieldMappingImportsEveryField;
var
  Document, ErrorText: string;
  Report: TTyImportReport;
begin
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="2"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    '  <Tool1>' + LineEnding +
    '    <Title><Value Value="greet"/></Title>' + LineEnding +
    '    <Filename><Value Value="cmd.exe"/></Filename>' + LineEnding +
    '    <CmdLineParams><Value Value="/c &quot;hello world&quot;"/></CmdLineParams>' + LineEnding +
    '    <WorkingDirectory><Value Value="C:\work"/></WorkingDirectory>' + LineEnding +
    '    <EnvironmentOverrides><Item Value="PATH=C:\bin"/></EnvironmentOverrides>' + LineEnding +
    '    <ShowConsole><Value Value="False"/></ShowConsole>' + LineEnding +
    '    <HideWindow><Value Value="True"/></HideWindow>' + LineEnding +
    '  </Tool1>' + LineEnding +
    '  <Tool2>' + LineEnding +
    '    <Title><Value Value="bare"/></Title>' + LineEnding +
    '    <Filename><Value Value="bare.exe"/></Filename>' + LineEnding +
    '  </Tool2>' + LineEnding +
    '</CONFIG>' + LineEnding;
  AssertTrue('the compatible document imports',
    TryImportExtTools(Document, Report, ErrorText));
  AssertEquals('both tools survive', 2, Length(Report.Tools));
  AssertEquals('the title maps to the tool name', 'greet',
    Report.Tools[0].Tool.Name);
  AssertEquals('the command maps to the executable', 'cmd.exe',
    Report.Tools[0].Tool.Executable);
  AssertEquals('the parameters split with quote grouping', 2,
    Length(Report.Tools[0].Tool.Arguments));
  AssertEquals('the flag survives the split', '/c',
    Report.Tools[0].Tool.Arguments[0]);
  AssertEquals('the quoted phrase stays one argument', 'hello world',
    Report.Tools[0].Tool.Arguments[1]);
  AssertEquals('the working directory maps', 'C:\work',
    Report.Tools[0].Tool.WorkingDirectory);
  AssertEquals('the environment override survives', 1,
    Length(Report.Tools[0].Environment));
  AssertEquals('the override keeps its pair', 'PATH=C:\bin',
    Report.Tools[0].Environment[0]);
  AssertEquals('the sparse tool keeps its name', 'bare',
    Report.Tools[1].Tool.Name);
  AssertEquals('a clean import reviews nothing', 0,
    Length(Report.ReviewItems));
end;

procedure TExtToolImportTests.TitleLeafSurvivesIntoDisplayTitle;
var
  Document, ErrorText: string;
  Report: TTyImportReport;
begin
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    ToolElement('greet',
    '    <Filename><Value Value="cmd.exe"/></Filename>' + LineEnding) +
    '</CONFIG>' + LineEnding;
  AssertTrue('the titled document imports',
    TryImportExtTools(Document, Report, ErrorText));
  AssertEquals('one tool survives', 1, Length(Report.Tools));
  AssertEquals('the title still maps to the tool name', 'greet',
    Report.Tools[0].Tool.Name);
  AssertEquals('the title survives into the display title', 'greet',
    Report.Tools[0].Tool.Title);
end;

procedure TExtToolImportTests.ScannerMappingKeepsKnownTokensAndReviewsUnknown;
var
  Document, ErrorText: string;
  Report: TTyImportReport;
begin
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    ToolElement('scanned',
    '    <Filename><Value Value="build.exe"/></Filename>' + LineEnding +
    '    <Scanners><Item Value="FPC"/><Item Value="make"/><Item Value="SomethingNew"/></Scanners>' + LineEnding) +
    '</CONFIG>' + LineEnding;
  AssertTrue('the document with scanners imports',
    TryImportExtTools(Document, Report, ErrorText));
  AssertEquals('one tool survives', 1, Length(Report.Tools));
  AssertEquals('the known tokens map', 2, Length(Report.Tools[0].Scanners));
  AssertEquals('the first token keeps its text', 'FPC',
    Report.Tools[0].Scanners[0]);
  AssertEquals('the second token keeps its text', 'make',
    Report.Tools[0].Scanners[1]);
  AssertEquals('the unknown token reviews exactly once', 1,
    Length(Report.ReviewItems));
  AssertTrue('the review names the tool: ' + Report.ReviewItems[0],
    Pos('scanned', Report.ReviewItems[0]) > 0);
  AssertTrue('the review names the token: ' + Report.ReviewItems[0],
    Pos('SomethingNew', Report.ReviewItems[0]) > 0);
end;

procedure TExtToolImportTests.MacroReferenceImportsVerbatimAndReviews;
var
  Document, ErrorText: string;
  Report: TTyImportReport;
begin
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="3"/>' + LineEnding +
    ToolElement('macroed',
    '    <Filename><Value Value="run.exe"/></Filename>' + LineEnding +
    '    <CmdLineParams><Value Value="--out $(ProjPath)"/></CmdLineParams>' + LineEnding) +
    '</CONFIG>' + LineEnding;
  AssertTrue('the document with a macro imports',
    TryImportExtTools(Document, Report, ErrorText));
  AssertEquals('one tool survives', 1, Length(Report.Tools));
  AssertEquals('the macro text stays verbatim in the arguments', 2,
    Length(Report.Tools[0].Tool.Arguments));
  AssertEquals('the reference is never silently expanded', '$(ProjPath)',
    Report.Tools[0].Tool.Arguments[1]);
  AssertEquals('the macro reviews exactly once', 1,
    Length(Report.ReviewItems));
  AssertTrue('the review names the reference: ' + Report.ReviewItems[0],
    Pos('$(ProjPath)', Report.ReviewItems[0]) > 0);
end;

procedure TExtToolImportTests.LegacyFlagsMapToScanners;
var
  Document, ErrorText: string;
  Report: TTyImportReport;
begin
  Document := '<?xml version="1.0"?>' + LineEnding +
    '<CONFIG>' + LineEnding +
    '  <Count Value="1"/>' + LineEnding +
    '  <Version Value="1"/>' + LineEnding +
    ToolElement('legacy',
    '    <Filename><Value Value="old.exe"/></Filename>' + LineEnding +
    '    <ScanOutputForFPCMessages><Value Value="True"/></ScanOutputForFPCMessages>' + LineEnding +
    '    <ShowAllOutput><Value Value="True"/></ShowAllOutput>' + LineEnding) +
    '</CONFIG>' + LineEnding;
  AssertTrue('the legacy document imports',
    TryImportExtTools(Document, Report, ErrorText));
  AssertEquals('one tool survives', 1, Length(Report.Tools));
  AssertEquals('both legacy flags map', 2,
    Length(Report.Tools[0].Scanners));
  AssertEquals('the FPC flag maps to its token', 'FPC',
    Report.Tools[0].Scanners[0]);
  AssertEquals('the show-all flag maps to its token', 'Show all',
    Report.Tools[0].Scanners[1]);
end;

procedure TExtToolImportTests.MalformedDocumentRefusesWithZeroTools;
var
  Report: TTyImportReport;
  ErrorText: string;
begin
  AssertFalse('a malformed document must not import',
    TryImportExtTools('not xml at all <', Report, ErrorText));
  AssertTrue('the refusal names a reason', ErrorText <> '');
  AssertEquals('nothing survives the refusal', 0, Length(Report.Tools));
end;

procedure TExtToolImportTests.MissingCountLoadsEmpty;
var
  Report: TTyImportReport;
  ErrorText: string;
begin
  AssertTrue('a document without tools is empty, not a failure',
    TryImportExtTools('<?xml version="1.0"?>' + LineEnding +
    '<CONFIG/>' + LineEnding, Report, ErrorText));
  AssertEquals('and it holds no tools', 0, Length(Report.Tools));
end;

initialization
  RegisterTest(TExtToolImportTests);

end.
