unit test_commandcenter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.commandcenter;

type
  TCommandCenterTests = class(TTestCase)
  private
    FCenter: TTyCommandCenter;
    FRan: string;
    FRegistry: TTyCommandRegistry;
    FMayRun: Boolean;
    procedure NoteEvent(Sender: TObject);
    procedure NoteRun(const AId: string);
    procedure TellState(const AId: string; var AState: TTyCommandState);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RegistrationKeepsStableId;
    procedure DisabledCommandsListWithReason;
    procedure ARetitledCommandListsByItsNewTitle;
    procedure EmptyQueryListsEveryCommand;
    procedure DocumentsAndRecentsFederate;
    procedure RankingKeepsRegistrationOrder;
    procedure ProjectFilesFederate;
    procedure WorkspaceFilesFederate;
    procedure TypedQueryFiltersToOneFileRow;
    procedure ProviderOrderKeepsFilesLast;
    procedure DocumentSymbolsFederate;
    procedure TypedQueryFiltersToOneSymbolRow;
    procedure ProviderOrderKeepsSymbolsLast;
    procedure SymbolRowCarriesLineAndColumn;
    procedure ProjectsFederate;
    procedure PackagesFederate;
    procedure TypedQueryFiltersToOneProjectRow;
    procedure ProviderOrderKeepsProjectsAndPackagesLast;
    procedure TemplatesFederate;
    procedure ApiMembersFederate;
    procedure TypedQueryFiltersToOneTemplateRow;
    procedure ProviderOrderKeepsTemplatesAndApiLast;
    procedure FormsFederate;
    procedure ComponentsFederate;
    procedure TypedQueryMatchesComponentByClassName;
    procedure ProviderOrderKeepsFormsAndComponentsLast;
    procedure LayoutsFederate;
    procedure TypedQueryFiltersToOneLayoutRow;
    procedure TypedQueryMatchesLayoutByPageId;
    procedure ProviderOrderKeepsLayoutsLast;
    procedure TestsFederate;
    procedure TypedQueryFiltersToOneTestRow;
    procedure TypedQueryMatchesTestByState;
    procedure ProviderOrderKeepsTestsLast;
    procedure HelpFederate;
    procedure TypedQueryFiltersToOneHelpRow;
    procedure TypedQueryMatchesHelpBySourceId;
    procedure ProviderOrderKeepsHelpLast;
    procedure SettingsFederate;
    procedure TypedQueryFiltersToOneSettingRow;
    procedure TypedQueryMatchesSettingByGroup;
    procedure ProviderOrderKeepsSettingsLast;
    procedure WorkspaceSymbolsFederate;
    procedure TypedQueryFiltersToOneWorkspaceRow;
    procedure TypedQueryMatchesWorkspaceByUnitName;
    procedure WorkspaceRowCarriesLineAndColumn;
    procedure ProviderOrderKeepsWorkspaceLast;
    procedure PrefixNarrowsToOneKindWhileSiblingStaysOut;
    procedure UnknownPrefixFallsBackToOrdinarySearch;
    procedure UppercasePrefixMatchesItsKind;
    procedure EmptyNeedleListsTheWholeKind;
    procedure WordsMatchInAnyPlace;
    procedure ACommandRunsWhatIsBoundToIt;
    procedure ADisabledCommandDoesNotRun;
    procedure ACommandCarriesItsIconAndCheckMark;
    procedure ACommandIsAskedForItsStateBeforeItRuns;
  end;

implementation

procedure TCommandCenterTests.SetUp;
begin
  inherited SetUp;
  FRegistry := TTyCommandRegistry.Create;
  FRegistry.RegisterCommand('workbench.open', 'Open', 'File');
  FRegistry.RegisterCommand('workbench.save', 'Save', 'File');
  FRegistry.RegisterCommand('workbench.build', 'Build', 'Build');
  FCenter := TTyCommandCenter.Create(FRegistry);
end;

procedure TCommandCenterTests.TearDown;
begin
  FCenter.Free;
  FCenter := nil;
  FRegistry.Free;
  FRegistry := nil;
  inherited TearDown;
end;

procedure TCommandCenterTests.RegistrationKeepsStableId;
var
  Found: TTyCenterItem;
begin
  AssertTrue('the registered command is found',
    FRegistry.TryFind('workbench.build', Found));
  AssertEquals('workbench.build', Found.Id);
  AssertEquals('Build', Found.Title);
  AssertEquals('Build', Found.Category);
end;

procedure TCommandCenterTests.DisabledCommandsListWithReason;
var
  Items: TTyCenterItems;
begin
  FRegistry.SetEnabled('workbench.build', False, 'No compiler was found.');
  Items := FCenter.Query('build', [], [], [], [], [], [], [], [], [], [], []);
  AssertEquals('a disabled command still lists', 1, Length(Items));
  AssertEquals('workbench.build', Items[0].Id);
  AssertFalse('it stays disabled', Items[0].Enabled);
  AssertEquals('No compiler was found.', Items[0].Reason);
end;

procedure TCommandCenterTests.ARetitledCommandListsByItsNewTitle;
var
  Items: TTyCenterItems;
begin
  FRegistry.SetTitle('workbench.build', 'Build Again');
  Items := FCenter.Query('again', [], [], [], [], [], [], [], [], [], [], []);
  AssertEquals('the new title is searched', 1, Length(Items));
  AssertEquals('and shown', 'Build Again', Items[0].Title);
  AssertEquals('under the same id', 'workbench.build', Items[0].Id);
  FRegistry.SetTitle('workbench.unknown', 'Nothing');
  AssertEquals('an unknown id adds nothing', 3, FRegistry.Count);
end;

procedure TCommandCenterTests.EmptyQueryListsEveryCommand;
var
  Items: TTyCenterItems;
begin
  Items := FCenter.Query('', [], [], [], [], [], [], [], [], [], [], []);
  AssertEquals('empty query lists every command', 3, Length(Items));
end;

procedure TCommandCenterTests.DocumentsAndRecentsFederate;
var
  Items: TTyCenterItems;
begin
  Items := FCenter.Query('hello', ['hello.lpr', 'other.pas'], ['hello.lpr'],
    [], [], [], [], [], [], [], [], []);
  AssertEquals('one document plus one recent match', 2, Length(Items));
  AssertEquals('hello.lpr', Items[0].Title);
  AssertEquals('hello.lpr', Items[1].Title);
end;

procedure TCommandCenterTests.RankingKeepsRegistrationOrder;
var
  Items: TTyCenterItems;
begin
  FRegistry.RegisterCommand('workbench.buildproject', 'Build Project', 'Build');
  Items := FCenter.Query('build', [], [], [], [], [], [], [], [], [], [], []);
  AssertEquals('both builds match', 2, Length(Items));
  AssertEquals('workbench.build', Items[0].Id);
  AssertEquals('workbench.buildproject', Items[1].Id);
end;

procedure TCommandCenterTests.ProjectFilesFederate;
var
  Items: TTyCenterItems;
begin
  Items := FCenter.Query('main', [], [], ['src/main.pas', 'other.pas'], [],
    [], [], [], [], [], [], []);
  AssertEquals('one project file matches', 1, Length(Items));
  AssertEquals('src/main.pas', Items[0].Title);
  AssertEquals('Project file', Items[0].Category);
  AssertEquals(Ord(cikProjectFile), Ord(Items[0].Kind));
end;

procedure TCommandCenterTests.WorkspaceFilesFederate;
var
  Items: TTyCenterItems;
begin
  Items := FCenter.Query('notes', [], [], [], ['notes.txt', 'other.pas'],
    [], [], [], [], [], [], []);
  AssertEquals('one workspace file matches', 1, Length(Items));
  AssertEquals('notes.txt', Items[0].Title);
  AssertEquals('Workspace file', Items[0].Category);
  AssertEquals(Ord(cikWorkspaceFile), Ord(Items[0].Kind));
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneFileRow;
var
  Items: TTyCenterItems;
begin
  Items := FCenter.Query('main', [], [], ['src/main.pas'], ['notes.txt'],
    [], [], [], [], [], [], []);
  AssertEquals('only the project file matches', 1, Length(Items));
  AssertEquals('src/main.pas', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsFilesLast;
var
  Items: TTyCenterItems;
begin
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    [], [], [], [], [], [], []);
  AssertEquals('commands plus one row per provider', 6, Length(Items));
  AssertEquals(Ord(cikRecent), Ord(Items[3].Kind));
  AssertEquals(Ord(cikProjectFile), Ord(Items[4].Kind));
  AssertEquals(Ord(cikWorkspaceFile), Ord(Items[5].Kind));
end;

function NewCenterSymbol(const AName, APath: string; ALine,
  AColumn: Integer): TTyCenterSymbol;
begin
  Result.Name := AName;
  Result.Path := APath;
  Result.Line := ALine;
  Result.Column := AColumn;
end;

procedure TCommandCenterTests.DocumentSymbolsFederate;
var
  Items: TTyCenterItems;
  Symbols: TTyCenterSymbols;
begin
  SetLength(Symbols, 2);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  Symbols[1] := NewCenterSymbol('Other', 'other.pas', 4, 1);
  Items := FCenter.Query('dosave', [], [], [], [], Symbols, [], [], [], [], [], []);
  AssertEquals('one symbol matches', 1, Length(Items));
  AssertEquals(Ord(cikDocumentSymbol), Ord(Items[0].Kind));
  AssertEquals('DoSave', Items[0].Title);
  AssertEquals('Document symbol', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneSymbolRow;
var
  Items: TTyCenterItems;
  Symbols: TTyCenterSymbols;
begin
  SetLength(Symbols, 2);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  Symbols[1] := NewCenterSymbol('DoLoad', 'demo.pas', 20, 1);
  Items := FCenter.Query('load', [], [], [], [], Symbols, [], [], [], [], [], []);
  AssertEquals('only the matching symbol lists', 1, Length(Items));
  AssertEquals('demo.pas', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsSymbolsLast;
var
  Items: TTyCenterItems;
  Symbols: TTyCenterSymbols;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, [], [], [], [], [], []);
  AssertEquals('commands plus one row per provider', 7, Length(Items));
  AssertEquals(Ord(cikRecent), Ord(Items[3].Kind));
  AssertEquals(Ord(cikProjectFile), Ord(Items[4].Kind));
  AssertEquals(Ord(cikWorkspaceFile), Ord(Items[5].Kind));
  AssertEquals(Ord(cikDocumentSymbol), Ord(Items[6].Kind));
end;

procedure TCommandCenterTests.SymbolRowCarriesLineAndColumn;
var
  Items: TTyCenterItems;
  Symbols: TTyCenterSymbols;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 3);
  Items := FCenter.Query('', [], [], [], [], Symbols, [], [], [], [], [], []);
  AssertEquals('the symbol lists', 4, Length(Items));
  AssertEquals('the symbol carries its line', 12, Items[3].Line);
  AssertEquals('the symbol carries its column', 3, Items[3].Column);
end;

function NewCenterFile(const AName, APath: string): TTyCenterFile;
begin
  Result.Name := AName;
  Result.Path := APath;
end;

procedure TCommandCenterTests.ProjectsFederate;
var
  Items: TTyCenterItems;
  Projects: TTyCenterFiles;
begin
  SetLength(Projects, 2);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  Projects[1] := NewCenterFile('other', 'other.lpi');
  Items := FCenter.Query('demo', [], [], [], [], [], Projects, [], [], [], [], []);
  AssertEquals('one project matches', 1, Length(Items));
  AssertEquals(Ord(cikProject), Ord(Items[0].Kind));
  AssertEquals('demo.lpi', Items[0].Id);
  AssertEquals('Project', Items[0].Category);
end;

procedure TCommandCenterTests.PackagesFederate;
var
  Items: TTyCenterItems;
  Packages: TTyCenterFiles;
begin
  SetLength(Packages, 2);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  Packages[1] := NewCenterFile('other', 'other.lpk');
  Items := FCenter.Query('shared', [], [], [], [], [], [], Packages, [], [], [], []);
  AssertEquals('one package matches', 1, Length(Items));
  AssertEquals(Ord(cikPackage), Ord(Items[0].Kind));
  AssertEquals('shared.lpk', Items[0].Id);
  AssertEquals('Package', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneProjectRow;
var
  Items: TTyCenterItems;
  Projects: TTyCenterFiles;
begin
  SetLength(Projects, 2);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  Projects[1] := NewCenterFile('sample', 'sample.lpi');
  Items := FCenter.Query('samp', [], [], [], [], [], Projects, [], [], [], [], []);
  AssertEquals('only the matching project lists', 1, Length(Items));
  AssertEquals('sample.lpi', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsProjectsAndPackagesLast;
var
  Items: TTyCenterItems;
  Symbols: TTyCenterSymbols;
  Projects: TTyCenterFiles;
  Packages: TTyCenterFiles;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  SetLength(Projects, 1);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  SetLength(Packages, 1);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, Projects, Packages, [], [], [], []);
  AssertEquals('commands plus one row per provider', 9, Length(Items));
  AssertEquals(Ord(cikDocumentSymbol), Ord(Items[6].Kind));
  AssertEquals(Ord(cikProject), Ord(Items[7].Kind));
  AssertEquals(Ord(cikPackage), Ord(Items[8].Kind));
end;

function NewCatalogEntry(const AName, AIdentity: string): TTyCenterCatalogEntry;
begin
  Result.Name := AName;
  Result.Identity := AIdentity;
end;

procedure TCommandCenterTests.TemplatesFederate;
var
  Items: TTyCenterItems;
  Templates: TTyCenterCatalogEntries;
begin
  SetLength(Templates, 2);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  Templates[1] := NewCatalogEntry('Other', 'other');
  Items := FCenter.Query('console', [], [], [], [], [], [], [], Templates, [], [], []);
  AssertEquals('one template matches', 1, Length(Items));
  AssertEquals(Ord(cikTemplate), Ord(Items[0].Kind));
  AssertEquals('console', Items[0].Id);
  AssertEquals('Template', Items[0].Category);
end;

procedure TCommandCenterTests.ApiMembersFederate;
var
  Api: TTyCenterCatalogEntries;
  Items: TTyCenterItems;
begin
  SetLength(Api, 2);
  Api[0] := NewCatalogEntry('TRefsTarget.Wanted', 'TRefsTarget.Wanted');
  Api[1] := NewCatalogEntry('other', 'other');
  Items := FCenter.Query('wanted', [], [], [], [], [], [], [], [], Api, [], []);
  AssertEquals('one API member matches', 1, Length(Items));
  AssertEquals(Ord(cikApiMember), Ord(Items[0].Kind));
  AssertEquals('TRefsTarget.Wanted', Items[0].Id);
  AssertEquals('API member', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneTemplateRow;
var
  Items: TTyCenterItems;
  Templates: TTyCenterCatalogEntries;
begin
  SetLength(Templates, 2);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  Templates[1] := NewCatalogEntry('Library Project', 'library');
  Items := FCenter.Query('libr', [], [], [], [], [], [], [], Templates, [], [], []);
  AssertEquals('only the matching template lists', 1, Length(Items));
  AssertEquals('library', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsTemplatesAndApiLast;
var
  Api: TTyCenterCatalogEntries;
  Items: TTyCenterItems;
  Packages: TTyCenterFiles;
  Projects: TTyCenterFiles;
  Symbols: TTyCenterSymbols;
  Templates: TTyCenterCatalogEntries;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  SetLength(Projects, 1);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  SetLength(Packages, 1);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  SetLength(Templates, 1);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TRefsTarget.Wanted', 'TRefsTarget.Wanted');
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, Projects, Packages, Templates, Api, [], []);
  AssertEquals('commands plus one row per provider', 11, Length(Items));
  AssertEquals(Ord(cikPackage), Ord(Items[8].Kind));
  AssertEquals(Ord(cikTemplate), Ord(Items[9].Kind));
  AssertEquals(Ord(cikApiMember), Ord(Items[10].Kind));
end;

function NewDesignerEntry(const AName, AClassName,
  AIdentity: string): TTyCenterDesignerEntry;
begin
  Result.Name := AName;
  Result.ClassName := AClassName;
  Result.Identity := AIdentity;
end;

procedure TCommandCenterTests.FormsFederate;
var
  Forms: TTyCenterDesignerEntries;
  Items: TTyCenterItems;
begin
  SetLength(Forms, 2);
  Forms[0] := NewDesignerEntry('MainForm', 'TTyForm', 'MainForm');
  Forms[1] := NewDesignerEntry('Other', 'TTyForm', 'Other');
  Items := FCenter.Query('mainform', [], [], [], [], [], [], [], [], [], Forms, []);
  AssertEquals('one form matches', 1, Length(Items));
  AssertEquals(Ord(cikForm), Ord(Items[0].Kind));
  AssertEquals('MainForm', Items[0].Id);
  AssertEquals('Form', Items[0].Category);
end;

procedure TCommandCenterTests.ComponentsFederate;
var
  Components: TTyCenterDesignerEntries;
  Items: TTyCenterItems;
begin
  SetLength(Components, 2);
  Components[0] := NewDesignerEntry('SaveButton', 'TATButton', 'SaveButton');
  Components[1] := NewDesignerEntry('Other', 'TATButton', 'Other');
  Items := FCenter.Query('savebutton', [], [], [], [], [], [], [], [], [], [], Components);
  AssertEquals('one component matches', 1, Length(Items));
  AssertEquals(Ord(cikComponent), Ord(Items[0].Kind));
  AssertEquals('SaveButton', Items[0].Id);
  AssertEquals('Component', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryMatchesComponentByClassName;
var
  Components: TTyCenterDesignerEntries;
  Items: TTyCenterItems;
begin
  SetLength(Components, 2);
  Components[0] := NewDesignerEntry('SaveButton', 'TATButton', 'SaveButton');
  Components[1] := NewDesignerEntry('ChartView', 'TATChart', 'ChartView');
  Items := FCenter.Query('tatchart', [], [], [], [], [], [], [], [], [], [], Components);
  AssertEquals('only the matching class lists', 1, Length(Items));
  AssertEquals('ChartView', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsFormsAndComponentsLast;
var
  Api: TTyCenterCatalogEntries;
  Components: TTyCenterDesignerEntries;
  Forms: TTyCenterDesignerEntries;
  Items: TTyCenterItems;
  Packages: TTyCenterFiles;
  Projects: TTyCenterFiles;
  Symbols: TTyCenterSymbols;
  Templates: TTyCenterCatalogEntries;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  SetLength(Projects, 1);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  SetLength(Packages, 1);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  SetLength(Templates, 1);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TRefsTarget.Wanted', 'TRefsTarget.Wanted');
  SetLength(Forms, 1);
  Forms[0] := NewDesignerEntry('MainForm', 'TTyForm', 'MainForm');
  SetLength(Components, 1);
  Components[0] := NewDesignerEntry('SaveButton', 'TATButton', 'SaveButton');
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, Projects, Packages, Templates, Api, Forms, Components);
  AssertEquals('commands plus one row per provider', 13, Length(Items));
  AssertEquals(Ord(cikApiMember), Ord(Items[10].Kind));
  AssertEquals(Ord(cikForm), Ord(Items[11].Kind));
  AssertEquals(Ord(cikComponent), Ord(Items[12].Kind));
end;

function NewLayoutEntry(const ACaption,
  APageId: string): TTyCenterLayoutEntry;
begin
  Result.Caption := ACaption;
  Result.PageId := APageId;
end;

procedure TCommandCenterTests.LayoutsFederate;
var
  Items: TTyCenterItems;
  Layouts: TTyCenterLayoutEntries;
begin
  SetLength(Layouts, 2);
  Layouts[0] := NewLayoutEntry('Output', 'output');
  Layouts[1] := NewLayoutEntry('Other', 'other');
  Items := FCenter.Query('output', [], [], [], [], [], [], [], [], [], [], [],
    Layouts);
  AssertEquals('one layout matches', 1, Length(Items));
  AssertEquals(Ord(cikLayout), Ord(Items[0].Kind));
  AssertEquals('output', Items[0].Id);
  AssertEquals('Layout', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneLayoutRow;
var
  Items: TTyCenterItems;
  Layouts: TTyCenterLayoutEntries;
begin
  SetLength(Layouts, 2);
  Layouts[0] := NewLayoutEntry('Terminal', 'terminal');
  Layouts[1] := NewLayoutEntry('Tasks', 'tasks');
  Items := FCenter.Query('term', [], [], [], [], [], [], [], [], [], [], [],
    Layouts);
  AssertEquals('only the matching layout lists', 1, Length(Items));
  AssertEquals('terminal', Items[0].Id);
end;

procedure TCommandCenterTests.TypedQueryMatchesLayoutByPageId;
var
  Items: TTyCenterItems;
  Layouts: TTyCenterLayoutEntries;
begin
  SetLength(Layouts, 2);
  Layouts[0] := NewLayoutEntry('Source', 'sourcecontrol');
  Layouts[1] := NewLayoutEntry('Tasks', 'tasks');
  Items := FCenter.Query('sourcecontrol', [], [], [], [], [], [], [], [], [],
    [], [], Layouts);
  AssertEquals('the page id match lists', 1, Length(Items));
  AssertEquals('sourcecontrol', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsLayoutsLast;
var
  Api: TTyCenterCatalogEntries;
  Components: TTyCenterDesignerEntries;
  Forms: TTyCenterDesignerEntries;
  Items: TTyCenterItems;
  Layouts: TTyCenterLayoutEntries;
  Packages: TTyCenterFiles;
  Projects: TTyCenterFiles;
  Symbols: TTyCenterSymbols;
  Templates: TTyCenterCatalogEntries;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  SetLength(Projects, 1);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  SetLength(Packages, 1);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  SetLength(Templates, 1);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TRefsTarget.Wanted', 'TRefsTarget.Wanted');
  SetLength(Forms, 1);
  Forms[0] := NewDesignerEntry('MainForm', 'TTyForm', 'MainForm');
  SetLength(Components, 1);
  Components[0] := NewDesignerEntry('SaveButton', 'TATButton', 'SaveButton');
  SetLength(Layouts, 1);
  Layouts[0] := NewLayoutEntry('Output', 'output');
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, Projects, Packages, Templates, Api, Forms, Components, Layouts);
  AssertEquals('commands plus one row per provider', 14, Length(Items));
  AssertEquals(Ord(cikComponent), Ord(Items[12].Kind));
  AssertEquals(Ord(cikLayout), Ord(Items[13].Kind));
end;

function NewTestEntry(const AName, AState,
  AIdentity: string): TTyCenterTestEntry;
begin
  Result.Name := AName;
  Result.State := AState;
  Result.Identity := AIdentity;
end;

procedure TCommandCenterTests.TestsFederate;
var
  Items: TTyCenterItems;
  Tests: TTyCenterTestEntries;
begin
  SetLength(Tests, 2);
  Tests[0] := NewTestEntry('TMathTests.Adds', 'passed',
    'TMathTests|TMathTests.Adds=passed');
  Tests[1] := NewTestEntry('TMathTests.Subtracts', 'passed',
    'TMathTests|TMathTests.Subtracts=passed');
  Items := FCenter.Query('adds', [], [], [], [], [], [], [], [], [], [], [],
    [], Tests);
  AssertEquals('one test matches', 1, Length(Items));
  AssertEquals(Ord(cikTest), Ord(Items[0].Kind));
  AssertEquals('TMathTests|TMathTests.Adds=passed', Items[0].Id);
  AssertEquals('Test', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneTestRow;
var
  Items: TTyCenterItems;
  Tests: TTyCenterTestEntries;
begin
  SetLength(Tests, 2);
  Tests[0] := NewTestEntry('TMathTests.Adds', 'passed',
    'TMathTests|TMathTests.Adds=passed');
  Tests[1] := NewTestEntry('TStringTests.Concats', 'passed',
    'TStringTests|TStringTests.Concats=passed');
  Items := FCenter.Query('concat', [], [], [], [], [], [], [], [], [], [], [],
    [], Tests);
  AssertEquals('only the matching test lists', 1, Length(Items));
  AssertEquals('TStringTests|TStringTests.Concats=passed', Items[0].Id);
end;

procedure TCommandCenterTests.TypedQueryMatchesTestByState;
var
  Items: TTyCenterItems;
  Tests: TTyCenterTestEntries;
begin
  SetLength(Tests, 2);
  Tests[0] := NewTestEntry('TMathTests.Adds', 'passed',
    'TMathTests|TMathTests.Adds=passed');
  Tests[1] := NewTestEntry('TMathTests.Divides', 'failed',
    'TMathTests|TMathTests.Divides=failed');
  Items := FCenter.Query('failed', [], [], [], [], [], [], [], [], [], [], [],
    [], Tests);
  AssertEquals('the state match lists', 1, Length(Items));
  AssertEquals('TMathTests|TMathTests.Divides=failed', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsTestsLast;
var
  Api: TTyCenterCatalogEntries;
  Components: TTyCenterDesignerEntries;
  Forms: TTyCenterDesignerEntries;
  Items: TTyCenterItems;
  Layouts: TTyCenterLayoutEntries;
  Packages: TTyCenterFiles;
  Projects: TTyCenterFiles;
  Symbols: TTyCenterSymbols;
  Templates: TTyCenterCatalogEntries;
  Tests: TTyCenterTestEntries;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  SetLength(Projects, 1);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  SetLength(Packages, 1);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  SetLength(Templates, 1);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TRefsTarget.Wanted', 'TRefsTarget.Wanted');
  SetLength(Forms, 1);
  Forms[0] := NewDesignerEntry('MainForm', 'TTyForm', 'MainForm');
  SetLength(Components, 1);
  Components[0] := NewDesignerEntry('SaveButton', 'TATButton', 'SaveButton');
  SetLength(Layouts, 1);
  Layouts[0] := NewLayoutEntry('Output', 'output');
  SetLength(Tests, 1);
  Tests[0] := NewTestEntry('TMathTests.Adds', 'passed',
    'TMathTests|TMathTests.Adds=passed');
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, Projects, Packages, Templates, Api, Forms, Components, Layouts,
    Tests);
  AssertEquals('commands plus one row per provider', 15, Length(Items));
  AssertEquals(Ord(cikLayout), Ord(Items[13].Kind));
  AssertEquals(Ord(cikTest), Ord(Items[14].Kind));
end;

function NewHelpEntry(const ASymbolName, ASourceId,
  AIdentity: string): TTyCenterHelpEntry;
begin
  Result.SymbolName := ASymbolName;
  Result.SourceId := ASourceId;
  Result.Identity := AIdentity;
end;

procedure TCommandCenterTests.HelpFederate;
var
  Help: TTyCenterHelpEntries;
  Items: TTyCenterItems;
begin
  SetLength(Help, 2);
  Help[0] := NewHelpEntry('TRefsTarget.Wanted', 'src-workspace',
    'help:0|TRefsTarget.Wanted');
  Help[1] := NewHelpEntry('TOther.Thing', 'src-rtl-cached',
    'help:0|TOther.Thing');
  Items := FCenter.Query('wanted', [], [], [], [], [], [], [], [], [], [], [],
    [], [], Help);
  AssertEquals('one help document matches', 1, Length(Items));
  AssertEquals(Ord(cikHelp), Ord(Items[0].Kind));
  AssertEquals('help:0|TRefsTarget.Wanted', Items[0].Id);
  AssertEquals('Help', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneHelpRow;
var
  Help: TTyCenterHelpEntries;
  Items: TTyCenterItems;
begin
  SetLength(Help, 2);
  Help[0] := NewHelpEntry('TRefsTarget.Wanted', 'src-workspace',
    'help:0|TRefsTarget.Wanted');
  Help[1] := NewHelpEntry('TRefsTarget.Other', 'src-workspace',
    'help:0|TRefsTarget.Other');
  Items := FCenter.Query('wanted', [], [], [], [], [], [], [], [], [], [], [],
    [], [], Help);
  AssertEquals('only the matching help document lists', 1, Length(Items));
  AssertEquals('help:0|TRefsTarget.Wanted', Items[0].Id);
end;

procedure TCommandCenterTests.TypedQueryMatchesHelpBySourceId;
var
  Help: TTyCenterHelpEntries;
  Items: TTyCenterItems;
begin
  SetLength(Help, 2);
  Help[0] := NewHelpEntry('TRefsTarget.Wanted', 'src-workspace',
    'help:0|TRefsTarget.Wanted');
  Help[1] := NewHelpEntry('TRefsTarget.Other', 'src-rtl-cached',
    'help:0|TRefsTarget.Other');
  Items := FCenter.Query('src-workspace', [], [], [], [], [], [], [], [], [],
    [], [], [], [], Help);
  AssertEquals('the source id match lists', 1, Length(Items));
  AssertEquals('help:0|TRefsTarget.Wanted', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsHelpLast;
var
  Api: TTyCenterCatalogEntries;
  Components: TTyCenterDesignerEntries;
  Forms: TTyCenterDesignerEntries;
  Help: TTyCenterHelpEntries;
  Items: TTyCenterItems;
  Layouts: TTyCenterLayoutEntries;
  Packages: TTyCenterFiles;
  Projects: TTyCenterFiles;
  Symbols: TTyCenterSymbols;
  Templates: TTyCenterCatalogEntries;
  Tests: TTyCenterTestEntries;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  SetLength(Projects, 1);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  SetLength(Packages, 1);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  SetLength(Templates, 1);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TRefsTarget.Wanted', 'TRefsTarget.Wanted');
  SetLength(Forms, 1);
  Forms[0] := NewDesignerEntry('MainForm', 'TTyForm', 'MainForm');
  SetLength(Components, 1);
  Components[0] := NewDesignerEntry('SaveButton', 'TATButton', 'SaveButton');
  SetLength(Layouts, 1);
  Layouts[0] := NewLayoutEntry('Output', 'output');
  SetLength(Tests, 1);
  Tests[0] := NewTestEntry('TMathTests.Adds', 'passed',
    'TMathTests|TMathTests.Adds=passed');
  SetLength(Help, 1);
  Help[0] := NewHelpEntry('TRefsTarget.Wanted', 'src-workspace',
    'help:0|TRefsTarget.Wanted');
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, Projects, Packages, Templates, Api, Forms, Components, Layouts,
    Tests, Help);
  AssertEquals('commands plus one row per provider', 16, Length(Items));
  AssertEquals(Ord(cikTest), Ord(Items[14].Kind));
  AssertEquals(Ord(cikHelp), Ord(Items[15].Kind));
end;

function NewSettingEntry(const AName, AGroup,
  AIdentity: string): TTyCenterSettingEntry;
begin
  Result.Name := AName;
  Result.Group := AGroup;
  Result.Identity := AIdentity;
end;

procedure TCommandCenterTests.SettingsFederate;
var
  Items: TTyCenterItems;
  Settings: TTyCenterSettingEntries;
begin
  SetLength(Settings, 2);
  Settings[0] := NewSettingEntry('bottom-page', 'layout',
    'setting:bottom-page');
  Settings[1] := NewSettingEntry('default-id', 'toolchain',
    'setting:default-id');
  Items := FCenter.Query('bottom-page', [], [], [], [], [], [], [], [], [], [],
    [], [], [], [], Settings);
  AssertEquals('one setting matches', 1, Length(Items));
  AssertEquals(Ord(cikSetting), Ord(Items[0].Kind));
  AssertEquals('setting:bottom-page', Items[0].Id);
  AssertEquals('Setting', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneSettingRow;
var
  Items: TTyCenterItems;
  Settings: TTyCenterSettingEntries;
begin
  SetLength(Settings, 2);
  Settings[0] := NewSettingEntry('bottom-page', 'layout',
    'setting:bottom-page');
  Settings[1] := NewSettingEntry('left-collapsed', 'layout',
    'setting:left-collapsed');
  Items := FCenter.Query('left-collapsed', [], [], [], [], [], [], [], [], [],
    [], [], [], [], [], Settings);
  AssertEquals('only the matching setting lists', 1, Length(Items));
  AssertEquals('setting:left-collapsed', Items[0].Id);
end;

procedure TCommandCenterTests.TypedQueryMatchesSettingByGroup;
var
  Items: TTyCenterItems;
  Settings: TTyCenterSettingEntries;
begin
  SetLength(Settings, 2);
  Settings[0] := NewSettingEntry('bottom-page', 'layout',
    'setting:bottom-page');
  Settings[1] := NewSettingEntry('default-id', 'toolchain',
    'setting:default-id');
  Items := FCenter.Query('toolchain', [], [], [], [], [], [], [], [], [], [],
    [], [], [], [], Settings);
  AssertEquals('the group match lists', 1, Length(Items));
  AssertEquals('setting:default-id', Items[0].Id);
end;

procedure TCommandCenterTests.ProviderOrderKeepsSettingsLast;
var
  Api: TTyCenterCatalogEntries;
  Components: TTyCenterDesignerEntries;
  Forms: TTyCenterDesignerEntries;
  Help: TTyCenterHelpEntries;
  Items: TTyCenterItems;
  Layouts: TTyCenterLayoutEntries;
  Packages: TTyCenterFiles;
  Projects: TTyCenterFiles;
  Settings: TTyCenterSettingEntries;
  Symbols: TTyCenterSymbols;
  Templates: TTyCenterCatalogEntries;
  Tests: TTyCenterTestEntries;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  SetLength(Projects, 1);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  SetLength(Packages, 1);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  SetLength(Templates, 1);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TRefsTarget.Wanted', 'TRefsTarget.Wanted');
  SetLength(Forms, 1);
  Forms[0] := NewDesignerEntry('MainForm', 'TTyForm', 'MainForm');
  SetLength(Components, 1);
  Components[0] := NewDesignerEntry('SaveButton', 'TATButton', 'SaveButton');
  SetLength(Layouts, 1);
  Layouts[0] := NewLayoutEntry('Output', 'output');
  SetLength(Tests, 1);
  Tests[0] := NewTestEntry('TMathTests.Adds', 'passed',
    'TMathTests|TMathTests.Adds=passed');
  SetLength(Help, 1);
  Help[0] := NewHelpEntry('TRefsTarget.Wanted', 'src-workspace',
    'help:0|TRefsTarget.Wanted');
  SetLength(Settings, 1);
  Settings[0] := NewSettingEntry('layout.bottom-page', 'layout',
    'setting:layout.bottom-page');
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, Projects, Packages, Templates, Api, Forms, Components, Layouts,
    Tests, Help, Settings);
  AssertEquals('commands plus one row per provider', 17, Length(Items));
  AssertEquals(Ord(cikHelp), Ord(Items[15].Kind));
  AssertEquals(Ord(cikSetting), Ord(Items[16].Kind));
end;

function NewWorkspaceEntry(const AQualifiedName, AUnitName, APath: string;
  ALine, AColumn: Integer; const AIdentity: string): TTyCenterWorkspaceEntry;
begin
  Result := Default(TTyCenterWorkspaceEntry);
  Result.QualifiedName := AQualifiedName;
  Result.UnitName := AUnitName;
  Result.Path := APath;
  Result.Line := ALine;
  Result.Column := AColumn;
  Result.Identity := AIdentity;
end;

procedure TCommandCenterTests.WorkspaceSymbolsFederate;
var
  Items: TTyCenterItems;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Workspace, 2);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Workspace[1] := NewWorkspaceEntry('TOtherScope.Other', 'other_unit',
    'other_unit.pas', 4, 5, 'TOtherScope.Other');
  Items := FCenter.Query('wantedprobe', [], [], [], [], [], [], [], [], [], [],
    [], [], [], [], [], Workspace);
  AssertEquals('one workspace symbol matches', 1, Length(Items));
  AssertEquals(Ord(cikWorkspaceSymbol), Ord(Items[0].Kind));
  AssertEquals('TApiProbe.WantedProbe', Items[0].Title);
  AssertEquals('Workspace symbol', Items[0].Category);
end;

procedure TCommandCenterTests.TypedQueryFiltersToOneWorkspaceRow;
var
  Items: TTyCenterItems;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Workspace, 2);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Workspace[1] := NewWorkspaceEntry('TApiProbe.OtherProbe', 'api_target',
    'api_target.pas', 20, 1, 'TApiProbe.OtherProbe');
  Items := FCenter.Query('otherprobe', [], [], [], [], [], [], [], [], [], [],
    [], [], [], [], [], Workspace);
  AssertEquals('only the matching workspace symbol lists', 1, Length(Items));
  AssertEquals('api_target.pas', Items[0].Id);
end;

procedure TCommandCenterTests.TypedQueryMatchesWorkspaceByUnitName;
var
  Items: TTyCenterItems;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Workspace, 2);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Workspace[1] := NewWorkspaceEntry('TOtherScope.Other', 'other_unit',
    'other_unit.pas', 4, 5, 'TOtherScope.Other');
  Items := FCenter.Query('other_unit', [], [], [], [], [], [], [], [], [], [],
    [], [], [], [], [], Workspace);
  AssertEquals('the unit name match lists', 1, Length(Items));
  AssertEquals('other_unit.pas', Items[0].Id);
end;

procedure TCommandCenterTests.WorkspaceRowCarriesLineAndColumn;
var
  Items: TTyCenterItems;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Workspace, 1);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Items := FCenter.Query('wantedprobe', [], [], [], [], [], [], [], [], [], [],
    [], [], [], [], [], Workspace);
  AssertEquals('one workspace symbol matches', 1, Length(Items));
  AssertEquals(10, Items[0].Line);
  AssertEquals(14, Items[0].Column);
end;

procedure TCommandCenterTests.ProviderOrderKeepsWorkspaceLast;
var
  Api: TTyCenterCatalogEntries;
  Components: TTyCenterDesignerEntries;
  Forms: TTyCenterDesignerEntries;
  Help: TTyCenterHelpEntries;
  Items: TTyCenterItems;
  Layouts: TTyCenterLayoutEntries;
  Packages: TTyCenterFiles;
  Projects: TTyCenterFiles;
  Settings: TTyCenterSettingEntries;
  Symbols: TTyCenterSymbols;
  Templates: TTyCenterCatalogEntries;
  Tests: TTyCenterTestEntries;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Symbols, 1);
  Symbols[0] := NewCenterSymbol('DoSave', 'demo.pas', 12, 1);
  SetLength(Projects, 1);
  Projects[0] := NewCenterFile('demo', 'demo.lpi');
  SetLength(Packages, 1);
  Packages[0] := NewCenterFile('shared', 'shared.lpk');
  SetLength(Templates, 1);
  Templates[0] := NewCatalogEntry('Console Project', 'console');
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TRefsTarget.Wanted', 'TRefsTarget.Wanted');
  SetLength(Forms, 1);
  Forms[0] := NewDesignerEntry('MainForm', 'TTyForm', 'MainForm');
  SetLength(Components, 1);
  Components[0] := NewDesignerEntry('SaveButton', 'TATButton', 'SaveButton');
  SetLength(Layouts, 1);
  Layouts[0] := NewLayoutEntry('Output', 'output');
  SetLength(Tests, 1);
  Tests[0] := NewTestEntry('TMathTests.Adds', 'passed',
    'TMathTests|TMathTests.Adds=passed');
  SetLength(Help, 1);
  Help[0] := NewHelpEntry('TRefsTarget.Wanted', 'src-workspace',
    'help:0|TRefsTarget.Wanted');
  SetLength(Settings, 1);
  Settings[0] := NewSettingEntry('layout.bottom-page', 'layout',
    'setting:layout.bottom-page');
  SetLength(Workspace, 1);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Items := FCenter.Query('', [], ['recent.pas'], ['proj.pas'], ['work.txt'],
    Symbols, Projects, Packages, Templates, Api, Forms, Components, Layouts,
    Tests, Help, Settings, Workspace);
  AssertEquals('commands plus one row per provider', 18, Length(Items));
  AssertEquals(Ord(cikSetting), Ord(Items[16].Kind));
  AssertEquals(Ord(cikWorkspaceSymbol), Ord(Items[17].Kind));
end;

procedure TCommandCenterTests.PrefixNarrowsToOneKindWhileSiblingStaysOut;
var
  Api: TTyCenterCatalogEntries;
  Items: TTyCenterItems;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TApiProbe.WantedProbe', 'TApiProbe.WantedProbe');
  SetLength(Workspace, 1);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Items := FCenter.Query('ws:wantedprobe', [], [], [], [], [], [], [], [], Api,
    [], [], [], [], [], [], Workspace);
  AssertEquals('the prefix narrows to one kind', 1, Length(Items));
  AssertEquals(Ord(cikWorkspaceSymbol), Ord(Items[0].Kind));
end;

procedure TCommandCenterTests.UnknownPrefixFallsBackToOrdinarySearch;
var
  Api: TTyCenterCatalogEntries;
  Items: TTyCenterItems;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TApiProbe.WantedProbe', 'TApiProbe.WantedProbe');
  SetLength(Workspace, 1);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Items := FCenter.Query('zz:wantedprobe', [], [], [], [], [], [], [], [], Api,
    [], [], [], [], [], [], Workspace);
  AssertEquals('an unknown prefix stays an ordinary search', 2,
    Length(Items));
end;

procedure TCommandCenterTests.UppercasePrefixMatchesItsKind;
var
  Api: TTyCenterCatalogEntries;
  Items: TTyCenterItems;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TApiProbe.WantedProbe', 'TApiProbe.WantedProbe');
  SetLength(Workspace, 1);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Items := FCenter.Query('WS:wantedprobe', [], [], [], [], [], [], [], [], Api,
    [], [], [], [], [], [], Workspace);
  AssertEquals('an uppercase prefix matches its kind', 1, Length(Items));
  AssertEquals(Ord(cikWorkspaceSymbol), Ord(Items[0].Kind));
end;

procedure TCommandCenterTests.EmptyNeedleListsTheWholeKind;
var
  Api: TTyCenterCatalogEntries;
  Items: TTyCenterItems;
  Workspace: TTyCenterWorkspaceEntries;
begin
  SetLength(Api, 1);
  Api[0] := NewCatalogEntry('TApiProbe.WantedProbe', 'TApiProbe.WantedProbe');
  SetLength(Workspace, 2);
  Workspace[0] := NewWorkspaceEntry('TApiProbe.WantedProbe', 'api_target',
    'api_target.pas', 10, 14, 'TApiProbe.WantedProbe');
  Workspace[1] := NewWorkspaceEntry('TOtherScope.Other', 'other_unit',
    'other_unit.pas', 4, 5, 'TOtherScope.Other');
  Items := FCenter.Query('ws:', [], [], [], [], [], [], [], [], Api,
    [], [], [], [], [], [], Workspace);
  AssertEquals('an empty needle lists the whole kind', 2, Length(Items));
  AssertEquals(Ord(cikWorkspaceSymbol), Ord(Items[0].Kind));
  AssertEquals(Ord(cikWorkspaceSymbol), Ord(Items[1].Kind));
end;

procedure TCommandCenterTests.NoteRun(const AId: string);
begin
  FRan := FRan + AId + ';';
end;

procedure TCommandCenterTests.NoteEvent(Sender: TObject);
begin
  FRan := FRan + 'event;';
end;

procedure TCommandCenterTests.TellState(const AId: string;
  var AState: TTyCommandState);
begin
  AState.Enabled := FMayRun;
  AState.Checked := FMayRun;
  if not FMayRun then
    AState.Reason := 'Not now, ' + AId + '.';
  AState.Title := 'Save this';
end;

procedure TCommandCenterTests.ACommandIsAskedForItsStateBeforeItRuns;
var
  Item: TTyCenterItem;
begin
  FRegistry.BindEvent('workbench.save', @NoteEvent, @TellState);
  AssertFalse('it says no', FRegistry.Run('workbench.save'));
  AssertTrue('found', FRegistry.TryFind('workbench.save', Item));
  AssertEquals('and why', 'Not now, workbench.save.', Item.Reason);
  FMayRun := True;
  AssertTrue('it says yes', FRegistry.Run('workbench.save'));
  AssertEquals('and ran', 'event;', FRan);
  FMayRun := False;
  FRegistry.RefreshAll;
  AssertTrue('found again', FRegistry.TryFind('workbench.save', Item));
  AssertFalse('all are asked at once', Item.Enabled or Item.Checked);
  AssertEquals('and may change their title', 'Save this', Item.Title);
end;

procedure TCommandCenterTests.WordsMatchInAnyPlace;
begin
  FRegistry.RegisterCommand('workbench.newitem', 'New Project or Item...',
    'File');
  AssertEquals('two words of the title', 1, Length(FCenter.Query('new item',
    [], [], [], [], [], [], [], [], [], [], [])));
  AssertEquals('one that is not there', 0, Length(FCenter.Query(
    'new nothing', [], [], [], [], [], [], [], [], [], [], [])));
end;

procedure TCommandCenterTests.ACommandRunsWhatIsBoundToIt;
begin
  AssertFalse('nothing is bound yet', FRegistry.IsBound('workbench.save'));
  AssertFalse('so nothing runs', FRegistry.Run('workbench.save'));
  FRegistry.Bind('workbench.save', @NoteRun);
  AssertTrue('it runs', FRegistry.Run('workbench.save'));
  AssertEquals('and is told which command it is', 'workbench.save;', FRan);
  try
    FRegistry.Bind('workbench.nothing', @NoteRun);
    Fail('a command nobody registered is refused');
  except
    on E: EArgumentException do
      AssertEquals('No command is registered as workbench.nothing.',
        E.Message);
  end;
end;

procedure TCommandCenterTests.ADisabledCommandDoesNotRun;
begin
  FRegistry.Bind('workbench.save', @NoteRun);
  FRegistry.SetEnabled('workbench.save', False, 'No file is open.');
  AssertFalse('it cannot run', FRegistry.CanRun('workbench.save'));
  AssertFalse('and does not', FRegistry.Run('workbench.save'));
  AssertEquals('', FRan);
end;

procedure TCommandCenterTests.ACommandCarriesItsIconAndCheckMark;
var
  Item: TTyCenterItem;
begin
  FRegistry.SetIcon('workbench.save', 'save');
  FRegistry.SetChecked('workbench.save', True);
  AssertTrue('found', FRegistry.TryFind('workbench.save', Item));
  AssertEquals('save', Item.Icon);
  AssertTrue('checked', Item.Checked);
end;

initialization
  RegisterTest(TCommandCenterTests);

end.
