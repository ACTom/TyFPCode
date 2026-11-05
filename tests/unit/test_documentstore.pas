unit test_documentstore;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.core.documentstore, test_support;

type
  TDocumentStoreTests = class(TTestCase)
  private
    FRoot: string;
    FStore: TTyDocumentStore;
    function WriteSource(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnEmptyStoreHasNoActiveDocument;
    procedure OpeningAddsADocumentAndActivatesIt;
    procedure SeveralDocumentsCoexistWithIndependentDirtyState;
    procedure OpeningAnAlreadyOpenPathActivatesItWithoutASecondCopy;
    procedure ClosingRemovesOnlyThatDocument;
    procedure ClosingTheActiveDocumentActivatesTheOneBeforeIt;
    procedure ClosingADocumentBeforeTheActiveOneKeepsItActive;
    procedure ClosingTheActiveDocumentWithLaterOnesStepsBack;
    procedure ClosingTheLastDocumentLeavesNoActive;
    procedure ActivateRejectsAnIndexOutOfRange;
    procedure ModifiedCountAndFirstModifiedIndexSeeEveryDocument;
    procedure ClearRemovesEverything;
    procedure OpeningAMissingPathRaisesAndStoresNothing;
  end;

implementation

const
  FirstText = 'program first;'#13#10'begin'#13#10'end.'#13#10;
  SecondText = 'program second;'#13#10'begin'#13#10'end.'#13#10;
  ThirdText = 'program third;'#13#10'begin'#13#10'end.'#13#10;
  FirstEdited = 'program first;'#13#10'begin'#13#10'end.'#13#10#13#10;
  SecondEdited = 'program second;'#13#10'begin'#13#10'end.'#13#10#13#10;
  ThirdEdited = 'program third;'#13#10'begin'#13#10'end.'#13#10#13#10;

procedure TDocumentStoreTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-store-');
  FStore := TTyDocumentStore.Create;
end;

procedure TDocumentStoreTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FStore.Free;
  FStore := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the store temp directory is removed: ' + FailedPath, Removed);
end;

function TDocumentStoreTests.WriteSource(const AName, AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TDocumentStoreTests.AnEmptyStoreHasNoActiveDocument;
begin
  AssertEquals('an empty store holds nothing', 0, FStore.Count);
  AssertNull('an empty store has no active document', FStore.Active);
  AssertEquals('an empty store has no active index', -1, FStore.ActiveIndex);
  AssertEquals('an empty store has nothing modified', 0,
    FStore.ModifiedCount);
  AssertEquals('an empty store has no first modified index', -1,
    FStore.FirstModifiedIndex);
end;

procedure TDocumentStoreTests.OpeningAddsADocumentAndActivatesIt;
var
  Path: string;
begin
  Path := WriteSource('first.lpr', FirstText);
  AssertEquals('the first document lands at index 0', 0, FStore.Open(Path));
  AssertEquals('the store holds one document', 1, FStore.Count);
  AssertEquals('the opened document is active', 0, FStore.ActiveIndex);
  AssertNotNull('the active document is reachable', FStore.Active);
  AssertEquals('the active document is the one opened',
    ExpandFileName(Path), FStore.Active.Path);
  AssertEquals('the whole file reached the document',
    UnicodeString(FirstText), FStore.Active.Text);
end;

procedure TDocumentStoreTests.SeveralDocumentsCoexistWithIndependentDirtyState;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.lpr', FirstText);
  SecondPath := WriteSource('second.lpr', SecondText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  AssertEquals('both documents are open', 2, FStore.Count);
  AssertEquals('the second is active', 1, FStore.ActiveIndex);
  FStore[0].ReplaceText(UnicodeString(FirstEdited));
  AssertTrue('the edited document is modified', FStore[0].Modified);
  AssertFalse('the untouched document is not modified', FStore[1].Modified);
  AssertEquals('one document is modified', 1, FStore.ModifiedCount);
  AssertEquals('the first modified index names it', 0,
    FStore.FirstModifiedIndex);
  AssertEquals('the untouched document keeps its own text',
    UnicodeString(SecondText), FStore[1].Text);
end;

procedure TDocumentStoreTests.
  OpeningAnAlreadyOpenPathActivatesItWithoutASecondCopy;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.lpr', FirstText);
  SecondPath := WriteSource('second.lpr', SecondText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  AssertEquals('re-opening the first returns its existing index', 0,
    FStore.Open(FirstPath));
  AssertEquals('no second copy was created', 2, FStore.Count);
  AssertEquals('the re-opened document became active', 0,
    FStore.ActiveIndex);
end;

procedure TDocumentStoreTests.ClosingRemovesOnlyThatDocument;
var
  FirstPath, SecondPath, ThirdPath: string;
begin
  FirstPath := WriteSource('first.lpr', FirstText);
  SecondPath := WriteSource('second.lpr', SecondText);
  ThirdPath := WriteSource('third.lpr', ThirdText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  FStore.Open(ThirdPath);
  AssertTrue('the middle document closes', FStore.Close(1));
  AssertEquals('two documents remain', 2, FStore.Count);
  AssertEquals('the first is untouched', ExpandFileName(FirstPath),
    FStore[0].Path);
  AssertEquals('the third slid down into its place',
    ExpandFileName(ThirdPath), FStore[1].Path);
end;

procedure TDocumentStoreTests.ClosingTheActiveDocumentActivatesTheOneBeforeIt;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.lpr', FirstText);
  SecondPath := WriteSource('second.lpr', SecondText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  AssertEquals('the second is active', 1, FStore.ActiveIndex);
  AssertTrue('the active document closes', FStore.Close(1));
  AssertEquals('one document remains', 1, FStore.Count);
  AssertEquals('the one before it became active', 0, FStore.ActiveIndex);
  AssertEquals('and it is the right one', ExpandFileName(FirstPath),
    FStore.Active.Path);
end;

procedure TDocumentStoreTests.ClosingADocumentBeforeTheActiveOneKeepsItActive;
var
  FirstPath, SecondPath, ThirdPath: string;
begin
  FirstPath := WriteSource('first.lpr', FirstText);
  SecondPath := WriteSource('second.lpr', SecondText);
  ThirdPath := WriteSource('third.lpr', ThirdText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  FStore.Open(ThirdPath);
  AssertEquals('the third is active', 2, FStore.ActiveIndex);
  AssertTrue('a document before the active one closes', FStore.Close(1));
  AssertEquals('the active index follows it down', 1, FStore.ActiveIndex);
  AssertEquals('and the same document is still active',
    ExpandFileName(ThirdPath), FStore.Active.Path);
  AssertTrue('the first becomes active', FStore.Activate(0));
  AssertTrue('a document after the active one closes', FStore.Close(1));
  AssertEquals('closing a later document leaves the active index alone', 0,
    FStore.ActiveIndex);
  AssertEquals('and the first is still active', ExpandFileName(FirstPath),
    FStore.Active.Path);
end;

procedure TDocumentStoreTests.ClosingTheActiveDocumentWithLaterOnesStepsBack;
var
  FirstPath, SecondPath, ThirdPath: string;
begin
  FirstPath := WriteSource('first.lpr', FirstText);
  SecondPath := WriteSource('second.lpr', SecondText);
  ThirdPath := WriteSource('third.lpr', ThirdText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  FStore.Open(ThirdPath);
  AssertTrue('the middle becomes active', FStore.Activate(1));
  AssertTrue('the active middle document closes', FStore.Close(1));
  AssertEquals('the one before it became active, not the one after', 0,
    FStore.ActiveIndex);
  AssertEquals('and it is the first', ExpandFileName(FirstPath),
    FStore.Active.Path);
  AssertEquals('the third slid down but was not activated',
    ExpandFileName(ThirdPath), FStore[1].Path);
end;

procedure TDocumentStoreTests.ClosingTheLastDocumentLeavesNoActive;
var
  Path: string;
begin
  Path := WriteSource('first.lpr', FirstText);
  FStore.Open(Path);
  AssertTrue('the only document closes', FStore.Close(0));
  AssertEquals('the store is empty', 0, FStore.Count);
  AssertEquals('nothing is active', -1, FStore.ActiveIndex);
  AssertNull('and the active document is nil', FStore.Active);
end;

procedure TDocumentStoreTests.ActivateRejectsAnIndexOutOfRange;
var
  Path: string;
begin
  Path := WriteSource('first.lpr', FirstText);
  FStore.Open(Path);
  AssertFalse('a negative index is refused', FStore.Activate(-1));
  AssertFalse('an index past the end is refused', FStore.Activate(1));
  AssertEquals('a refused activation changes nothing', 0,
    FStore.ActiveIndex);
  AssertFalse('closing an index past the end is refused', FStore.Close(7));
  AssertEquals('a refused close changes nothing', 1, FStore.Count);
end;

procedure TDocumentStoreTests.ModifiedCountAndFirstModifiedIndexSeeEveryDocument;
var
  FirstPath, SecondPath, ThirdPath: string;
begin
  FirstPath := WriteSource('first.lpr', FirstText);
  SecondPath := WriteSource('second.lpr', SecondText);
  ThirdPath := WriteSource('third.lpr', ThirdText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  FStore.Open(ThirdPath);
  FStore[2].ReplaceText(UnicodeString(ThirdEdited));
  FStore[1].ReplaceText(UnicodeString(SecondEdited));
  AssertEquals('two documents are modified', 2, FStore.ModifiedCount);
  AssertEquals('the first modified index is the lowest, not the latest', 1,
    FStore.FirstModifiedIndex);
end;

procedure TDocumentStoreTests.ClearRemovesEverything;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.lpr', FirstText);
  SecondPath := WriteSource('second.lpr', SecondText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  FStore.Clear;
  AssertEquals('clearing empties the store', 0, FStore.Count);
  AssertEquals('clearing leaves nothing active', -1, FStore.ActiveIndex);
  AssertNull('and no active document', FStore.Active);
end;

procedure TDocumentStoreTests.OpeningAMissingPathRaisesAndStoresNothing;
var
  MissingPath, Raised: string;
begin
  MissingPath := IncludeTrailingPathDelimiter(FRoot) + 'no-such-file.lpr';
  Raised := '';
  try
    FStore.Open(MissingPath);
  except
    on E: Exception do
      Raised := E.Message;
  end;
  AssertTrue('opening a missing path raises', Raised <> '');
  AssertEquals('a failed open stores nothing', 0, FStore.Count);
  AssertEquals('a failed open leaves nothing active', -1,
    FStore.ActiveIndex);
end;

initialization
  RegisterTest(TDocumentStoreTests);

end.
