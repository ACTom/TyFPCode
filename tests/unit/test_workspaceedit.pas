unit test_workspaceedit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.documentstore, tyfpcode.core.workspaceedit;

type
  TWorkspaceEditTests = class(TTestCase)
  private
    FRoot: string;
    function FilePath(const AName: string): string;
    function SpanEdit(AOffset, ALength: Integer; const AExpected,
      AReplacement: UnicodeString): TTyWorkspaceSpanEdit;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure MultiFileCommitSucceeds;
    procedure StaleVersionRefusesWithoutTouchingAnything;
    procedure OverlappingSpansRefuse;
    procedure UndoRestoresOriginalBytes;
    procedure MissingFileRefuses;
    procedure EmptyEditCommitsTrivially;
  end;

implementation

procedure TWorkspaceEditTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('ty fpcode workspaceedit ');
end;

procedure TWorkspaceEditTests.TearDown;
var
  FailedPath: string;
begin
  AssertTrue('The edit tree must be removable',
    RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TWorkspaceEditTests.FilePath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
end;

function TWorkspaceEditTests.SpanEdit(AOffset, ALength: Integer;
  const AExpected, AReplacement: UnicodeString): TTyWorkspaceSpanEdit;
begin
  Result.Offset := AOffset;
  Result.Length := ALength;
  Result.ExpectedText := AExpected;
  Result.Replacement := AReplacement;
end;

procedure TWorkspaceEditTests.MultiFileCommitSucceeds;
var
  DocumentIndex: Integer;
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('open.pas'), 'const X = 1;');
  WriteTestFile(FilePath('closed.pas'), 'const Y = 2;');
  Store := TTyDocumentStore.Create;
  try
    DocumentIndex := Store.Open(FilePath('open.pas'));
    Edit := Default(TTyWorkspaceEdit);
    SetLength(Edit.Files, 2);
    Edit.Files[0].Path := FilePath('open.pas');
    Edit.Files[0].BaseVersion := Store.Documents[DocumentIndex].Version;
    SetLength(Edit.Files[0].Spans, 1);
    Edit.Files[0].Spans[0] := SpanEdit(7, 1, 'X', 'Why');
    Edit.Files[1].Path := FilePath('closed.pas');
    Edit.Files[1].BaseVersion := 0;
    SetLength(Edit.Files[1].Spans, 1);
    Edit.Files[1].Spans[0] := SpanEdit(7, 1, 'Y', 'Zed');
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertTrue('a valid edit commits', Transaction.Commit(Edit, Reason));
      AssertEquals('the open document carries the replacement',
        UnicodeString('const Why = 1;'),
        Store.Documents[DocumentIndex].Text);
      AssertEquals('the closed file carries the replacement',
        'const Zed = 2;', ReadTestFile(FilePath('closed.pas')));
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TWorkspaceEditTests.StaleVersionRefusesWithoutTouchingAnything;
var
  DocumentIndex: Integer;
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('open.pas'), 'const X = 1;');
  WriteTestFile(FilePath('closed.pas'), 'const Y = 2;');
  Store := TTyDocumentStore.Create;
  try
    DocumentIndex := Store.Open(FilePath('open.pas'));
    Edit := Default(TTyWorkspaceEdit);
    SetLength(Edit.Files, 2);
    Edit.Files[0].Path := FilePath('open.pas');
    Edit.Files[0].BaseVersion :=
      Store.Documents[DocumentIndex].Version + 1;
    SetLength(Edit.Files[0].Spans, 1);
    Edit.Files[0].Spans[0] := SpanEdit(7, 1, 'X', 'Why');
    Edit.Files[1].Path := FilePath('closed.pas');
    Edit.Files[1].BaseVersion := 0;
    SetLength(Edit.Files[1].Spans, 1);
    Edit.Files[1].Spans[0] := SpanEdit(7, 1, 'Y', 'Zed');
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertFalse('a stale version refuses',
        Transaction.Commit(Edit, Reason));
      AssertTrue('the reason names the stale file',
        Pos('open.pas', Reason) > 0);
      AssertEquals('the open document is untouched',
        UnicodeString('const X = 1;'),
        Store.Documents[DocumentIndex].Text);
      AssertEquals('the closed file is untouched by a refused edit',
        'const Y = 2;', ReadTestFile(FilePath('closed.pas')));
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TWorkspaceEditTests.OverlappingSpansRefuse;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('overlap.pas'), 'const XYZ = 1;');
  Store := TTyDocumentStore.Create;
  try
    Edit := Default(TTyWorkspaceEdit);
    SetLength(Edit.Files, 1);
    Edit.Files[0].Path := FilePath('overlap.pas');
    Edit.Files[0].BaseVersion := 0;
    SetLength(Edit.Files[0].Spans, 2);
    Edit.Files[0].Spans[0] := SpanEdit(7, 2, 'XY', 'AB');
    Edit.Files[0].Spans[1] := SpanEdit(8, 2, 'YZ', 'BC');
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertFalse('overlapping spans refuse validation',
        Transaction.Validate(Edit, Reason));
      AssertFalse('overlapping spans refuse the commit',
        Transaction.Commit(Edit, Reason));
      AssertEquals('the file is untouched', 'const XYZ = 1;',
        ReadTestFile(FilePath('overlap.pas')));
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TWorkspaceEditTests.UndoRestoresOriginalBytes;
var
  DocumentIndex: Integer;
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('open.pas'), 'const X = 1;');
  WriteTestFile(FilePath('closed.pas'), 'const Y = 2;');
  Store := TTyDocumentStore.Create;
  try
    DocumentIndex := Store.Open(FilePath('open.pas'));
    Edit := Default(TTyWorkspaceEdit);
    SetLength(Edit.Files, 2);
    Edit.Files[0].Path := FilePath('open.pas');
    Edit.Files[0].BaseVersion := Store.Documents[DocumentIndex].Version;
    SetLength(Edit.Files[0].Spans, 1);
    Edit.Files[0].Spans[0] := SpanEdit(7, 1, 'X', 'Why');
    Edit.Files[1].Path := FilePath('closed.pas');
    Edit.Files[1].BaseVersion := 0;
    SetLength(Edit.Files[1].Spans, 1);
    Edit.Files[1].Spans[0] := SpanEdit(7, 1, 'Y', 'Zed');
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertTrue('a valid edit commits', Transaction.Commit(Edit, Reason));
      AssertTrue('the commit undoes', Transaction.Undo(Reason));
      AssertEquals('the open document is restored',
        UnicodeString('const X = 1;'),
        Store.Documents[DocumentIndex].Text);
      AssertEquals('the closed file is restored byte for byte',
        'const Y = 2;', ReadTestFile(FilePath('closed.pas')));
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TWorkspaceEditTests.MissingFileRefuses;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
begin
  Store := TTyDocumentStore.Create;
  try
    Edit := Default(TTyWorkspaceEdit);
    SetLength(Edit.Files, 1);
    Edit.Files[0].Path := FilePath('gone.pas');
    Edit.Files[0].BaseVersion := 0;
    SetLength(Edit.Files[0].Spans, 1);
    Edit.Files[0].Spans[0] := SpanEdit(1, 1, 'X', 'Y');
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertFalse('a missing file refuses',
        Transaction.Commit(Edit, Reason));
      AssertTrue('the reason names the file',
        Pos('gone.pas', Reason) > 0);
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TWorkspaceEditTests.EmptyEditCommitsTrivially;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
begin
  Store := TTyDocumentStore.Create;
  try
    Edit := Default(TTyWorkspaceEdit);
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertTrue('an empty edit commits', Transaction.Commit(Edit, Reason));
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

initialization
  RegisterTest(TWorkspaceEditTests);

end.
