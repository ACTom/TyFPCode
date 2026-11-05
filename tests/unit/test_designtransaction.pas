unit test_designtransaction;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.documentstore, tyfpcode.core.workspaceedit,
  tyfpcode.design.transaction;

type
  TDesignerTransactionTests = class(TTestCase)
  private
    FRoot: string;
    function FilePath(const AName: string): string;
    function SampleLfm(const AExtra: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure FreshBaseCommitsAndBumpsTheDocument;
    procedure StaleBaseRefusesByName;
    procedure InvalidPayloadRefusesWithTheStoreUntouched;
    procedure UndoRestoresTheExactBeforeText;
    procedure StalePascalHalfRefusesWithNothingWritten;
  end;

implementation

procedure TDesignerTransactionTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('ty fpcode designtransaction ');
end;

procedure TDesignerTransactionTests.TearDown;
var
  FailedPath: string;
begin
  AssertTrue('The edit tree must be removable',
    RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TDesignerTransactionTests.FilePath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
end;

function TDesignerTransactionTests.SampleLfm(const AExtra: string): string;
begin
  Result := 'object M19Form: TTyForm' + #13#10 +
    '  Width = 480' + #13#10 +
    AExtra +
    'end' + #13#10;
end;

procedure TDesignerTransactionTests.FreshBaseCommitsAndBumpsTheDocument;
var
  BeforeVersion, NewVersion: QWord;
  Reason: string;
  Store: TTyDocumentStore;
  Transaction: TTyDesignerTransaction;
begin
  WriteTestFile(FilePath('unit1.lfm'), SampleLfm(''));
  Store := TTyDocumentStore.Create;
  try
    Store.Open(FilePath('unit1.lfm'));
    BeforeVersion := Store.Documents[0].Version;
    Transaction := TTyDesignerTransaction.Create(Store);
    try
      AssertTrue('a fresh base commits',
        Transaction.Commit(FilePath('unit1.lfm'),
          SampleLfm('  Caption = ''Moved''' + #13#10),
          Int64(BeforeVersion), 'Move M19Button', NewVersion, Reason));
      AssertTrue('the document version advances', NewVersion > BeforeVersion);
      AssertTrue('the new caption lands',
        Pos('Moved', Store.Documents[0].Text) > 0);
      AssertEquals('the label is remembered', 'Move M19Button',
        Transaction.LabelText);
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TDesignerTransactionTests.StaleBaseRefusesByName;
var
  NewVersion: QWord;
  Reason: string;
  Store: TTyDocumentStore;
  Transaction: TTyDesignerTransaction;
begin
  WriteTestFile(FilePath('unit1.lfm'), SampleLfm(''));
  Store := TTyDocumentStore.Create;
  try
    Store.Open(FilePath('unit1.lfm'));
    Store.Documents[0].ReplaceText(SampleLfm('  Caption = ''New''' + #13#10));
    Transaction := TTyDesignerTransaction.Create(Store);
    try
      AssertFalse('a stale base refuses',
        Transaction.Commit(FilePath('unit1.lfm'),
          SampleLfm('  Caption = ''Stale''' + #13#10), 0,
          'Move M19Button', NewVersion, Reason));
      AssertTrue('the refusal names LfmDocumentVersion',
        Pos('LfmDocumentVersion', Reason) > 0);
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TDesignerTransactionTests.InvalidPayloadRefusesWithTheStoreUntouched;
var
  BeforeText: string;
  NewVersion: QWord;
  Reason: string;
  Store: TTyDocumentStore;
  Transaction: TTyDesignerTransaction;
begin
  WriteTestFile(FilePath('unit1.lfm'), SampleLfm(''));
  Store := TTyDocumentStore.Create;
  try
    Store.Open(FilePath('unit1.lfm'));
    BeforeText := Store.Documents[0].Text;
    Transaction := TTyDesignerTransaction.Create(Store);
    try
      AssertFalse('an invalid payload refuses',
        Transaction.Commit(FilePath('unit1.lfm'), 'not an lfm at all',
          Int64(Store.Documents[0].Version), 'Move M19Button', NewVersion,
          Reason));
      AssertEquals('the store keeps its text', BeforeText,
        Store.Documents[0].Text);
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TDesignerTransactionTests.UndoRestoresTheExactBeforeText;
var
  BeforeText: string;
  NewVersion, RestoredVersion: QWord;
  Reason: string;
  Store: TTyDocumentStore;
  Transaction: TTyDesignerTransaction;
begin
  WriteTestFile(FilePath('unit1.lfm'), SampleLfm(''));
  Store := TTyDocumentStore.Create;
  try
    Store.Open(FilePath('unit1.lfm'));
    BeforeText := Store.Documents[0].Text;
    Transaction := TTyDesignerTransaction.Create(Store);
    try
      AssertTrue('a fresh base commits',
        Transaction.Commit(FilePath('unit1.lfm'),
          SampleLfm('  Caption = ''Moved''' + #13#10),
          Int64(Store.Documents[0].Version), 'Move M19Button', NewVersion,
          Reason));
      AssertTrue('undo restores',
        Transaction.Undo(RestoredVersion, Reason));
      AssertEquals('the exact before text returns', BeforeText,
        Store.Documents[0].Text);
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TDesignerTransactionTests.StalePascalHalfRefusesWithNothingWritten;
var
  Edit: TTyWorkspaceEdit;
  LfmBefore, PasBefore: string;
  Reason: string;
  Store: TTyDocumentStore;
  Transaction: TTyDesignerTransaction;
begin
  WriteTestFile(FilePath('unit1.lfm'), SampleLfm(''));
  WriteTestFile(FilePath('unit1.pas'), 'unit unit1;' + #13#10);
  Store := TTyDocumentStore.Create;
  try
    Store.Open(FilePath('unit1.lfm'));
    Store.Open(FilePath('unit1.pas'));
    LfmBefore := Store.Documents[Store.IndexOfPath(FilePath('unit1.lfm'))].Text;
    PasBefore := Store.Documents[Store.IndexOfPath(FilePath('unit1.pas'))].Text;
    SetLength(Edit.Files, 2);
    Edit.Files[0].Path := FilePath('unit1.lfm');
    Edit.Files[0].BaseVersion :=
      Store.Documents[Store.IndexOfPath(FilePath('unit1.lfm'))].Version;
    SetLength(Edit.Files[0].Spans, 1);
    Edit.Files[0].Spans[0].Offset := 1;
    Edit.Files[0].Spans[0].Length := Length(LfmBefore);
    Edit.Files[0].Spans[0].ExpectedText := UnicodeString(LfmBefore);
    Edit.Files[0].Spans[0].Replacement :=
      UnicodeString(SampleLfm('  Caption = ''Moved''' + #13#10));
    Edit.Files[1].Path := FilePath('unit1.pas');
    Edit.Files[1].BaseVersion := 0;
    SetLength(Edit.Files[1].Spans, 1);
    Store.Documents[Store.IndexOfPath(FilePath('unit1.pas'))].ReplaceText(
      'unit unit1;' + #13#10 + 'fresh;' + #13#10);
    Edit.Files[1].Spans[0].Offset := 1;
    Edit.Files[1].Spans[0].Length := Length(PasBefore);
    Edit.Files[1].Spans[0].ExpectedText := UnicodeString(PasBefore);
    Edit.Files[1].Spans[0].Replacement := 'unit unit1; stale;';
    Transaction := TTyDesignerTransaction.Create(Store);
    try
      AssertFalse('a stale pascal half refuses',
        Transaction.CommitEdit(Edit, 'Create M19ButtonClick', Reason));
      AssertTrue('the refusal names the pascal file',
        Pos('unit1.pas', Reason) > 0);
      AssertEquals('the lfm half is not written', LfmBefore,
        Store.Documents[Store.IndexOfPath(FilePath('unit1.lfm'))].Text);
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

initialization
  RegisterTest(TDesignerTransactionTests);

end.
