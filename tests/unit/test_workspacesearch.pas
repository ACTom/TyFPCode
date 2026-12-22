unit test_workspacesearch;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.documentstore,
  tyfpcode.core.package, tyfpcode.core.project,
  tyfpcode.core.workspacegraph, tyfpcode.core.workspacesearch;

type
  TWorkspaceSearchTests = class(TTestCase)
  private
    function FixturePath(const AName: string): string;
    function SearchProject: TTyProject;
    function SearchResults(const ANeedle: UnicodeString;
      AGraph: TTyWorkspaceGraph;
      AStore: TTyDocumentStore): TTyWorkspaceSearchReport;
  published
    procedure SearchFindsMatchesAcrossTwoFiles;
    procedure SearchHonoursTheGraphScope;
    procedure SearchReportsTheSearchedScopeWithoutDuplicates;
    procedure SearchReadsOpenDocumentsAtTheirVersion;
    procedure AnEmptyNeedleFindsNothing;
    procedure AHitCarriesItsLinePreview;
    procedure ALongLinePreviewStopsAtTwoHundredCharacters;
    procedure HitsThatTouchEachOtherAreAllFound;
    procedure AFileListedUnderAnotherSpellingIsSearchedOnce;
  end;

implementation

uses
  test_support;

function TWorkspaceSearchTests.FixturePath(const AName: string): string;
begin
  Result := TestsDirectory + 'fixtures' + PathDelim +
    'search' + PathDelim + AName;
end;

function TWorkspaceSearchTests.SearchProject: TTyProject;
begin
  Result := TTyProject.Create(
    IncludeTrailingPathDelimiter(ExtractFileDir(FixturePath('alpha.pas'))) +
    'search.lpi', ExtractFileDir(FixturePath('alpha.pas')), '');
  Result.AddUnit(FixturePath('alpha.pas'), 'Alpha', True);
  Result.AddUnit(FixturePath('beta.pas'), 'Beta', True);
end;

function TWorkspaceSearchTests.SearchResults(const ANeedle: UnicodeString;
  AGraph: TTyWorkspaceGraph;
  AStore: TTyDocumentStore): TTyWorkspaceSearchReport;
begin
  Result := TTyWorkspaceSearch.Run(
    TTyWorkspaceSearch.Request(ANeedle, [], AGraph, AStore));
end;

procedure TWorkspaceSearchTests.SearchFindsMatchesAcrossTwoFiles;
var
  Graph: TTyWorkspaceGraph;
  InAlpha, InBeta: Integer;
  Index: Integer;
  Project: TTyProject;
  Report: TTyWorkspaceSearchReport;
  Store: TTyDocumentStore;
begin
  Project := SearchProject;
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(Project);
    Report := SearchResults('tyfpcode_search_marker', Graph, Store);
    AssertEquals('the marker occurs three times across two files', 3,
      Length(Report.Results));
    InAlpha := 0;
    InBeta := 0;
    for Index := 0 to High(Report.Results) do
    begin
      AssertTrue('every match carries a line', Report.Results[Index].Line > 0);
      AssertTrue('every match carries a column',
        Report.Results[Index].Column > 0);
      AssertEquals('every match spans the needle', 22,
        Report.Results[Index].Length);
      if Report.Results[Index].Path = FixturePath('alpha.pas') then
        Inc(InAlpha)
      else if Report.Results[Index].Path = FixturePath('beta.pas') then
        Inc(InBeta);
    end;
    AssertEquals('alpha.pas holds one occurrence', 1, InAlpha);
    AssertEquals('beta.pas holds two occurrences', 2, InBeta);
  finally
    Store.Free;
    Graph.Free;
  end;
end;

procedure TWorkspaceSearchTests.SearchHonoursTheGraphScope;
var
  Graph: TTyWorkspaceGraph;
  Index: Integer;
  Package: TTyPackage;
  Project: TTyProject;
  Report: TTyWorkspaceSearchReport;
  SeesGamma: Boolean;
  Store: TTyDocumentStore;
begin
  Project := SearchProject;
  Package := TTyPackage.Create(
    IncludeTrailingPathDelimiter(ExtractFileDir(FixturePath('gamma.pas'))) +
    'search.lpk', ExtractFileDir(FixturePath('gamma.pas')), '');
  Package.SetName('SearchPkg');
  Package.AddFile(FixturePath('gamma.pas'), 'Gamma', True);
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(Project);
    Report := SearchResults('tyfpcode_search_marker', Graph, Store);
    SeesGamma := False;
    for Index := 0 to High(Report.Results) do
      if Report.Results[Index].Path = FixturePath('gamma.pas') then
        SeesGamma := True;
    AssertFalse('an unlinked package file is not searched', SeesGamma);
    Graph.AddPackage(Package);
    Report := SearchResults('tyfpcode_search_marker', Graph, Store);
    SeesGamma := False;
    for Index := 0 to High(Report.Results) do
      if Report.Results[Index].Path = FixturePath('gamma.pas') then
        SeesGamma := True;
    AssertTrue('a linked package file joins the scope', SeesGamma);
  finally
    Store.Free;
    Graph.Free;
  end;
end;

procedure TWorkspaceSearchTests.SearchReportsTheSearchedScopeWithoutDuplicates;
var
  Graph: TTyWorkspaceGraph;
  Index: Integer;
  Package: TTyPackage;
  Project: TTyProject;
  Report: TTyWorkspaceSearchReport;
  SeesAlpha, SeesBeta: Integer;
  Store: TTyDocumentStore;
begin
  Project := SearchProject;
  Package := TTyPackage.Create(
    IncludeTrailingPathDelimiter(ExtractFileDir(FixturePath('alpha.pas'))) +
    'search.lpk', ExtractFileDir(FixturePath('alpha.pas')), '');
  Package.SetName('SearchPkg');
  Package.AddFile(FixturePath('alpha.pas'), 'Alpha', True);
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(Project);
    Graph.AddPackage(Package);
    Report := SearchResults('tyfpcode_search_marker', Graph, Store);
    SeesAlpha := 0;
    SeesBeta := 0;
    for Index := 0 to High(Report.Files) do
    begin
      if Report.Files[Index] = FixturePath('alpha.pas') then
        Inc(SeesAlpha);
      if Report.Files[Index] = FixturePath('beta.pas') then
        Inc(SeesBeta);
    end;
    AssertEquals('alpha.pas is listed once despite two owners', 1,
      SeesAlpha);
    AssertEquals('beta.pas is listed', 1, SeesBeta);
  finally
    Store.Free;
    Graph.Free;
  end;
end;

procedure TWorkspaceSearchTests.SearchReadsOpenDocumentsAtTheirVersion;
var
  DocumentIndex: Integer;
  Graph: TTyWorkspaceGraph;
  Index: Integer;
  Project: TTyProject;
  Report: TTyWorkspaceSearchReport;
  SeesMemory: Boolean;
  Store: TTyDocumentStore;
begin
  Project := SearchProject;
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(Project);
    DocumentIndex := Store.Open(FixturePath('alpha.pas'));
    Store.Documents[DocumentIndex].ReplaceText(
      'unit Alpha;' + #13#10 + 'tyfpcode_memory_marker' + #13#10);
    Report := SearchResults('tyfpcode_memory_marker', Graph, Store);
    AssertEquals('the unsaved marker is found once', 1,
      Length(Report.Results));
    AssertEquals('it is found in the open document',
      FixturePath('alpha.pas'), Report.Results[0].Path);
    AssertEquals('it carries the document version',
      Store.Documents[DocumentIndex].Version, Report.Results[0].DocumentVersion);
    SeesMemory := False;
    Report := SearchResults('SearchMarker', Graph, Store);
    for Index := 0 to High(Report.Results) do
      if Report.Results[Index].Path = FixturePath('alpha.pas') then
        SeesMemory := True;
    AssertFalse('the on-disk text is not searched for an open document',
      SeesMemory);
  finally
    Store.Free;
    Graph.Free;
  end;
end;

procedure TWorkspaceSearchTests.AHitCarriesItsLinePreview;
var
  Graph: TTyWorkspaceGraph;
  Store: TTyDocumentStore;
  Report: TTyWorkspaceSearchReport;
  DocumentIndex: Integer;
begin
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(SearchProject);
    DocumentIndex := Store.Open(FixturePath('alpha.pas'));
    Store.Documents[DocumentIndex].ReplaceText(
      'unit Alpha;'#13#10#9'  Wanted := 1;  '#13#10'end.'#13#10);
    Report := SearchResults('Wanted', Graph, Store);
    AssertEquals('one hit', 1, Length(Report.Results));
    AssertEquals('the preview is its line without leading blanks',
      'Wanted := 1;  ', string(Report.Results[0].Preview));
  finally
    Store.Free;
    Graph.Free;
  end;
end;

procedure TWorkspaceSearchTests.ALongLinePreviewStopsAtTwoHundredCharacters;
var
  Graph: TTyWorkspaceGraph;
  Store: TTyDocumentStore;
  Report: TTyWorkspaceSearchReport;
  DocumentIndex: Integer;
begin
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(SearchProject);
    DocumentIndex := Store.Open(FixturePath('alpha.pas'));
    Store.Documents[DocumentIndex].ReplaceText(UnicodeString(
      'unit Alpha;'#10'Wanted' + StringOfChar('x', 500) + #10'end.'));
    Report := SearchResults('Wanted', Graph, Store);
    AssertEquals('one hit', 1, Length(Report.Results));
    AssertEquals('the preview is cut at 200 characters', 200,
      Length(Report.Results[0].Preview));
  finally
    Store.Free;
    Graph.Free;
  end;
end;

procedure TWorkspaceSearchTests.HitsThatTouchEachOtherAreAllFound;
var
  DocumentIndex: Integer;
  Graph: TTyWorkspaceGraph;
  Report: TTyWorkspaceSearchReport;
  Store: TTyDocumentStore;
begin
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(SearchProject);
    DocumentIndex := Store.Open(FixturePath('alpha.pas'));
    Store.Documents[DocumentIndex].ReplaceText(
      'unit Alpha;'#10'zqzqzq'#10'zq'#10);
    Report := SearchResults('zq', Graph, Store);
    AssertEquals('every hit is reported', 4, Length(Report.Results));
    AssertEquals('the second starts where the first ends', 3,
      Report.Results[1].Column);
    AssertEquals('the last is on its own line', 3, Report.Results[3].Line);
  finally
    Store.Free;
    Graph.Free;
  end;
end;

procedure TWorkspaceSearchTests.AFileListedUnderAnotherSpellingIsSearchedOnce;
var
  Graph: TTyWorkspaceGraph;
  Package: TTyPackage;
  Report: TTyWorkspaceSearchReport;
  Store: TTyDocumentStore;
begin
  Package := TTyPackage.Create(
    IncludeTrailingPathDelimiter(ExtractFileDir(FixturePath('alpha.pas'))) +
    'search.lpk', ExtractFileDir(FixturePath('alpha.pas')), '');
  Package.SetName('SearchPkg');
  Package.AddFile(UpperCase(FixturePath('alpha.pas')), 'Alpha', True);
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(SearchProject);
    Graph.AddPackage(Package);
    Report := SearchResults('tyfpcode_search_marker', Graph, Store);
    AssertEquals('the file is searched under one spelling', 2,
      Length(Report.Files));
    AssertEquals('and its hits are not doubled', 3, Length(Report.Results));
  finally
    Store.Free;
    Graph.Free;
  end;
end;

procedure TWorkspaceSearchTests.AnEmptyNeedleFindsNothing;
var
  Graph: TTyWorkspaceGraph;
  Project: TTyProject;
  Report: TTyWorkspaceSearchReport;
  Store: TTyDocumentStore;
begin
  Project := SearchProject;
  Graph := TTyWorkspaceGraph.Create;
  Store := TTyDocumentStore.Create;
  try
    Graph.AddProject(Project);
    Report := SearchResults('', Graph, Store);
    AssertEquals('an empty needle matches nothing', 0,
      Length(Report.Results));
    AssertEquals('but the scope is still reported', 2,
      Length(Report.Files));
  finally
    Store.Free;
    Graph.Free;
  end;
end;

initialization
  RegisterTest(TWorkspaceSearchTests);

end.
