unit test_editortabs;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.editortabs,
  test_support;

type
  TEditorTabsTests = class(TTestCase)
  private
    FTabs: TTyEditorTabs;
    FRoot: string;
    function MakeFile(const AName: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OpeningAnOpenPathActivatesIt;
    procedure APreviewReplacesThePreviousPreview;
    procedure APromotedPreviewIsNotReplaced;
    procedure ANewTabOpensRightOfTheActiveOne;
    procedure AUnitWithAFormOpensAsOneModuleTab;
    procedure OpeningTheFormActivatesItsModule;
    procedure ClosingTheActiveTabActivatesItsRightNeighbour;
    procedure ClosingTheLastTabLeavesNoActiveTab;
    procedure CloseOthersAndCloseToTheRightListIndicesHighestFirst;
    procedure PathsMatchCaseInsensitively;
    procedure TheCaptionMarksAnUnsavedTab;
    procedure WelcomeIsOneTab;
    procedure ATextTabIsReusedById;
    procedure ATextTabShowsItsTitle;
    procedure AMergeTabIsKeyedByItsPath;
    procedure AFlowTabIsKeyedByItsId;
    procedure EveryChangeAdvancesTheRevision;
  end;

implementation

procedure TEditorTabsTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-tabs-'));
  FTabs := TTyEditorTabs.Create;
end;

procedure TEditorTabsTests.TearDown;
begin
  FTabs.Free;
  inherited TearDown;
end;

function TEditorTabsTests.MakeFile(const AName: string): string;
begin
  Result := FRoot + AName;
  WriteTestFile(Result, 'x');
end;

procedure TEditorTabsTests.OpeningAnOpenPathActivatesIt;
var
  A, B: string;
begin
  A := MakeFile('a.pas');
  B := MakeFile('b.pas');
  FTabs.OpenFile(A, False);
  FTabs.OpenFile(B, False);
  AssertEquals('reopening a returns its tab', 0, FTabs.OpenFile(A, False));
  AssertEquals('without adding one', 2, FTabs.Count);
  AssertEquals('and activates it', 0, FTabs.Active);
end;

procedure TEditorTabsTests.APreviewReplacesThePreviousPreview;
var
  Index: Integer;
begin
  FTabs.OpenFile(MakeFile('a.pas'), False);
  Index := FTabs.OpenFile(MakeFile('b.pas'), True);
  AssertTrue('b is a preview', FTabs[Index].Preview);
  AssertEquals('the next preview takes the same place', Index,
    FTabs.OpenFile(MakeFile('c.pas'), True));
  AssertEquals('so there are still two tabs', 2, FTabs.Count);
  AssertEquals('and the preview now shows c', 'c.pas',
    ExtractFileName(FTabs[Index].Path));
end;

procedure TEditorTabsTests.APromotedPreviewIsNotReplaced;
var
  Index: Integer;
begin
  Index := FTabs.OpenFile(MakeFile('b.pas'), True);
  FTabs.Promote(Index);
  AssertFalse('a promoted tab is no preview', FTabs[Index].Preview);
  FTabs.OpenFile(MakeFile('c.pas'), True);
  AssertEquals('the next preview is a new tab', 2, FTabs.Count);
  AssertEquals('and b is still there', 'b.pas', ExtractFileName(FTabs[0].Path));
end;

procedure TEditorTabsTests.ANewTabOpensRightOfTheActiveOne;
begin
  FTabs.OpenFile(MakeFile('a.pas'), False);
  FTabs.OpenFile(MakeFile('b.pas'), False);
  FTabs.Active := 0;
  AssertEquals('c opens beside a', 1, FTabs.OpenFile(MakeFile('c.pas'), False));
  AssertEquals('and b moves right', 'b.pas', ExtractFileName(FTabs[2].Path));
end;

procedure TEditorTabsTests.AUnitWithAFormOpensAsOneModuleTab;
var
  UnitPath, FormPath: string;
  Index: Integer;
begin
  UnitPath := MakeFile('unit1.pas');
  FormPath := MakeFile('unit1.lfm');
  Index := FTabs.OpenFile(UnitPath, False);
  AssertTrue('the unit opens as a module', FTabs[Index].Kind = etkModule);
  AssertEquals('which knows its form', FormPath, FTabs[Index].FormPath);
  AssertTrue('and shows code first', FTabs[Index].View = mvCode);
  AssertTrue('a unit without a form is plain code',
    FTabs[FTabs.OpenFile(MakeFile('plain.pas'), False)].Kind = etkCode);
end;

procedure TEditorTabsTests.OpeningTheFormActivatesItsModule;
var
  Index: Integer;
begin
  Index := FTabs.OpenFile(MakeFile('unit1.pas'), False);
  MakeFile('unit1.lfm');
  FTabs.Free;
  FTabs := TTyEditorTabs.Create;
  Index := FTabs.OpenFile(FRoot + 'unit1.pas', False);
  FTabs.OpenFile(MakeFile('other.pas'), False);
  AssertEquals('opening the form returns the module', Index,
    FTabs.OpenFile(FRoot + 'unit1.lfm', False));
  AssertTrue('which now shows the form', FTabs[Index].View = mvLfm);
  AssertEquals('and no extra tab appears', 2, FTabs.Count);
end;

procedure TEditorTabsTests.ClosingTheActiveTabActivatesItsRightNeighbour;
begin
  FTabs.OpenFile(MakeFile('a.pas'), False);
  FTabs.OpenFile(MakeFile('b.pas'), False);
  FTabs.OpenFile(MakeFile('c.pas'), False);
  FTabs.Active := 1;
  FTabs.Close(1);
  AssertEquals('the right neighbour becomes active', 1, FTabs.Active);
  AssertEquals('and it is c', 'c.pas', ExtractFileName(FTabs[FTabs.Active].Path));
  FTabs.Close(1);
  AssertEquals('closing the rightmost activates its left neighbour', 0,
    FTabs.Active);
end;

procedure TEditorTabsTests.ClosingTheLastTabLeavesNoActiveTab;
begin
  FTabs.OpenFile(MakeFile('a.pas'), False);
  FTabs.Close(0);
  AssertEquals('no tabs remain', 0, FTabs.Count);
  AssertEquals('and none is active', -1, FTabs.Active);
end;

procedure TEditorTabsTests.CloseOthersAndCloseToTheRightListIndicesHighestFirst;
var
  Indices: TTyIntegerArray;
begin
  FTabs.OpenFile(MakeFile('a.pas'), False);
  FTabs.OpenFile(MakeFile('b.pas'), False);
  FTabs.OpenFile(MakeFile('c.pas'), False);
  FTabs.OpenFile(MakeFile('d.pas'), False);
  Indices := FTabs.CloseOthers(1);
  AssertEquals('three others', 3, Length(Indices));
  AssertEquals('highest first', 3, Indices[0]);
  AssertEquals('then 2', 2, Indices[1]);
  AssertEquals('then 0', 0, Indices[2]);
  Indices := FTabs.CloseToTheRight(1);
  AssertEquals('two to the right', 2, Length(Indices));
  AssertEquals('highest first', 3, Indices[0]);
end;

procedure TEditorTabsTests.PathsMatchCaseInsensitively;
var
  A: string;
begin
  A := MakeFile('Unit1.pas');
  FTabs.OpenFile(A, False);
  AssertEquals('another spelling finds the same tab', 0,
    FTabs.IndexOfPath(UpperCase(A)));
end;

procedure TEditorTabsTests.TheCaptionMarksAnUnsavedTab;
begin
  FTabs.OpenFile(MakeFile('a.pas'), False);
  AssertEquals('a saved tab shows its file name', 'a.pas', FTabs.Caption(0, False));
  AssertEquals('an unsaved one starts with a dot', UTF8Encode(WideChar($25CF)) +
    ' a.pas', FTabs.Caption(0, True));
end;

procedure TEditorTabsTests.WelcomeIsOneTab;
var
  Index: Integer;
begin
  Index := FTabs.OpenWelcome;
  AssertTrue('the tab is Welcome', FTabs[Index].Kind = etkWelcome);
  AssertEquals('it is called Welcome', 'Welcome', FTabs.Caption(Index, False));
  AssertEquals('opening it again reuses it', Index, FTabs.OpenWelcome);
  AssertEquals('so there is one', 1, FTabs.Count);
end;

procedure TEditorTabsTests.ATextTabIsReusedById;
var
  First, Other: Integer;
begin
  First := FTabs.OpenText('api-explorer', 'API Explorer');
  AssertTrue('the tab is text', FTabs[First].Kind = etkText);
  AssertEquals('it keeps its id', 'api-explorer', FTabs[First].Id);
  Other := FTabs.OpenFile(MakeFile('a.pas'), False);
  AssertTrue('a file opens beside it', Other <> First);
  AssertEquals('the same id reuses the tab', First,
    FTabs.OpenText('api-explorer', 'API Explorer'));
  AssertEquals('and activates it', First, FTabs.Active);
  AssertEquals('so there are two', 2, FTabs.Count);
  AssertTrue('another id is another tab',
    FTabs.OpenText('other', 'Other') <> First);
  AssertEquals('so there are three', 3, FTabs.Count);
end;

procedure TEditorTabsTests.ATextTabShowsItsTitle;
var
  Index: Integer;
begin
  Index := FTabs.OpenText('api-explorer', 'API Explorer');
  AssertEquals('the caption is the title', 'API Explorer',
    FTabs.Caption(Index, False));
  AssertEquals('a text tab has no shown path', '', FTabs.ShownPath(Index));
end;

procedure TEditorTabsTests.AMergeTabIsKeyedByItsPath;
var
  First, Index: Integer;
  Path: string;
begin
  Path := MakeFile('c.pas');
  First := FTabs.OpenMerge(Path);
  AssertTrue('the tab is a merge tab', FTabs[First].Kind = etkMerge);
  AssertEquals('the caption names the file', 'c.pas (Merge)',
    FTabs.Caption(First, False));
  AssertEquals('a merge tab shows no path', '', FTabs.ShownPath(First));
  AssertEquals('the same path reuses the tab', First,
    FTabs.OpenMerge(Path));
  AssertEquals('so there is one', 1, FTabs.Count);
  AssertEquals('it is found by its path', First, FTabs.IndexOfMerge(Path));
  AssertEquals('a file lookup does not find it', -1,
    FTabs.IndexOfPath(Path));
  Index := FTabs.OpenFile(Path, False);
  AssertTrue('opening the file is another tab', Index <> First);
  AssertTrue('and a code tab', FTabs[Index].Kind = etkCode);
end;

procedure TEditorTabsTests.AFlowTabIsKeyedByItsId;
var
  First, Index: Integer;
begin
  First := FTabs.OpenFlow('new-item', 'New Item');
  AssertTrue('the tab is a flow tab', FTabs[First].Kind = etkFlow);
  AssertEquals('the caption is the title', 'New Item',
    FTabs.Caption(First, False));
  AssertEquals('a flow tab shows no path', '', FTabs.ShownPath(First));
  AssertEquals('the same id reuses the tab', First,
    FTabs.OpenFlow('new-item', 'New Item'));
  AssertEquals('so there is one', 1, FTabs.Count);
  AssertEquals('it is found by its id', First, FTabs.IndexOfFlow('new-item'));
  AssertEquals('a text lookup does not find it', -1,
    FTabs.IndexOfText('new-item'));
  Index := FTabs.OpenFlow('export-lazarus', 'Export');
  AssertTrue('another id is another tab', Index <> First);
  AssertEquals('no file lookup finds a flow tab', -1, FTabs.IndexOfPath(''));
end;

procedure TEditorTabsTests.EveryChangeAdvancesTheRevision;
var
  Before: QWord;
begin
  Before := FTabs.Revision;
  FTabs.OpenFile(MakeFile('a.pas'), False);
  AssertTrue('opening advances it', FTabs.Revision > Before);
  Before := FTabs.Revision;
  FTabs.Close(0);
  AssertTrue('closing advances it', FTabs.Revision > Before);
end;

initialization
  RegisterTest(TEditorTabsTests);
end.
