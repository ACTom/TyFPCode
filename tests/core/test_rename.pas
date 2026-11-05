unit test_rename;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.documentstore, tyfpcode.core.workspaceedit,
  tyfpcode.lang.protocol, tyfpcode.lang.rename, tyfpcode.ui.renameview;

type
  TFakeRenameSurface = class(TInterfacedObject, ITyRenameSurface)
  private
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property Rows: TStringList read FRows;
  end;

  TRenameTests = class(TTestCase)
  private
    FRoot: string;
    function FilePath(const AName: string): string;
    function OccurrenceResponse: TTyLangResponse;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure BuildListsEveryFileAndSpanThenCommits;
    procedure BuildRefusesAnInvalidNewName;
    procedure BuildRefusesAnUnknownOutcome;
    procedure BuildRefusesAnEmptyScope;
    procedure BuildRefusesASpanlessOccurrence;
    procedure PreviewListsEveryFileAndSpan;
  end;

implementation

constructor TFakeRenameSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeRenameSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeRenameSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeRenameSurface.BeginUpdate;
begin
end;

procedure TFakeRenameSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeRenameSurface.EndUpdate;
begin
end;

procedure TRenameTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('ty fpcode rename ');
end;

procedure TRenameTests.TearDown;
var
  FailedPath: string;
begin
  AssertTrue('The rename tree must be removable',
    RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TRenameTests.FilePath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
end;

function TRenameTests.OccurrenceResponse: TTyLangResponse;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.Outcome := loOk;
  Result.SearchedCount := 2;
  Result.AddItem('OldName', '', FilePath('first.pas'), 1, 7, 0);
  Result.Items[0].Length := 7;
  Result.AddItem('OldName', '', FilePath('first.pas'), 1, 26, 0);
  Result.Items[1].Length := 7;
  Result.AddItem('OldName', '', FilePath('second.pas'), 1, 7, 0);
  Result.Items[2].Length := 7;
end;

procedure TRenameTests.BuildListsEveryFileAndSpanThenCommits;
var
  DocumentIndex: Integer;
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Response: TTyLangResponse;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('first.pas'),
    'const OldName = 1; const OldName = 2;');
  WriteTestFile(FilePath('second.pas'), 'const OldName = 3;');
  Store := TTyDocumentStore.Create;
  try
    DocumentIndex := Store.Open(FilePath('first.pas'));
    Response := OccurrenceResponse;
    AssertTrue('occurrences build an edit',
      TTyRenameEditBuilder.BuildEdit(Response, 'NewName', Store, Edit,
        Reason));
    AssertEquals('the preview lists two files', 2, Length(Edit.Files));
    AssertEquals('the first file lists two spans', 2,
      Length(Edit.Files[0].Spans));
    AssertEquals('the span offsets reach the occurrences', 7,
      Edit.Files[0].Spans[0].Offset);
    AssertEquals('the second span offset follows', 26,
      Edit.Files[0].Spans[1].Offset);
    AssertEquals('the expected text names the old identifier',
      UnicodeString('OldName'), Edit.Files[0].Spans[0].ExpectedText);
    AssertEquals('the replacement names the new identifier',
      UnicodeString('NewName'), Edit.Files[0].Spans[0].Replacement);
    AssertEquals('the open file carries its store version',
      Store.Documents[DocumentIndex].Version,
      Edit.Files[0].BaseVersion);
    Transaction := TTyWorkspaceEditTransaction.Create(Store);
    try
      AssertTrue('the previewed edit commits',
        Transaction.Commit(Edit, Reason));
      AssertEquals('the open file is renamed',
        UnicodeString('const NewName = 1; const NewName = 2;'),
        Store.Documents[DocumentIndex].Text);
      AssertEquals('the closed file is renamed',
        'const NewName = 3;', ReadTestFile(FilePath('second.pas')));
    finally
      Transaction.Free;
    end;
  finally
    Store.Free;
  end;
end;

procedure TRenameTests.BuildRefusesAnInvalidNewName;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Response: TTyLangResponse;
  Store: TTyDocumentStore;
begin
  WriteTestFile(FilePath('first.pas'),
    'const OldName = 1; const OldName = 2;');
  WriteTestFile(FilePath('second.pas'), 'const OldName = 3;');
  Store := TTyDocumentStore.Create;
  try
    Response := OccurrenceResponse;
    AssertFalse('an empty name refuses',
      TTyRenameEditBuilder.BuildEdit(Response, '', Store, Edit, Reason));
    AssertFalse('a name starting with a digit refuses',
      TTyRenameEditBuilder.BuildEdit(Response, '1abc', Store, Edit,
        Reason));
    AssertFalse('a name with a space refuses',
      TTyRenameEditBuilder.BuildEdit(Response, 'has space', Store, Edit,
        Reason));
    AssertTrue('the reason says why', Pos('identifier', Reason) > 0);
    AssertEquals('nothing was built', 0, Length(Edit.Files));
  finally
    Store.Free;
  end;
end;

procedure TRenameTests.BuildRefusesAnUnknownOutcome;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Response: TTyLangResponse;
  Store: TTyDocumentStore;
begin
  Store := TTyDocumentStore.Create;
  try
    FillChar(Response, SizeOf(Response), 0);
    Response.Outcome := loUnknown;
    Response.Reason := 'the caret names nothing';
    AssertFalse('an unknown outcome refuses',
      TTyRenameEditBuilder.BuildEdit(Response, 'NewName', Store, Edit,
        Reason));
    AssertTrue('the worker reason is carried',
      Pos('the caret names nothing', Reason) > 0);
  finally
    Store.Free;
  end;
end;

procedure TRenameTests.BuildRefusesAnEmptyScope;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Response: TTyLangResponse;
  Store: TTyDocumentStore;
begin
  Store := TTyDocumentStore.Create;
  try
    FillChar(Response, SizeOf(Response), 0);
    Response.Outcome := loOk;
    Response.SearchedCount := 0;
    AssertFalse('an unsearched answer refuses',
      TTyRenameEditBuilder.BuildEdit(Response, 'NewName', Store, Edit,
        Reason));
    AssertTrue('the reason says nothing was searched',
      Pos('nothing was searched', Reason) > 0);
  finally
    Store.Free;
  end;
end;

procedure TRenameTests.BuildRefusesASpanlessOccurrence;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Response: TTyLangResponse;
  Store: TTyDocumentStore;
begin
  WriteTestFile(FilePath('first.pas'),
    'const OldName = 1; const OldName = 2;');
  WriteTestFile(FilePath('second.pas'), 'const OldName = 3;');
  Store := TTyDocumentStore.Create;
  try
    Response := OccurrenceResponse;
    Response.Items[1].Length := 0;
    AssertFalse('a spanless occurrence refuses',
      TTyRenameEditBuilder.BuildEdit(Response, 'NewName', Store, Edit,
        Reason));
    AssertTrue('the reason names the file',
      Pos('first.pas', Reason) > 0);
  finally
    Store.Free;
  end;
end;

procedure TRenameTests.PreviewListsEveryFileAndSpan;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Response: TTyLangResponse;
  Store: TTyDocumentStore;
  Surface: TFakeRenameSurface;
  SurfaceRef: ITyRenameSurface;
  View: TTyRenameView;
begin
  WriteTestFile(FilePath('first.pas'),
    'const OldName = 1; const OldName = 2;');
  WriteTestFile(FilePath('second.pas'), 'const OldName = 3;');
  Store := TTyDocumentStore.Create;
  Surface := TFakeRenameSurface.Create;
  SurfaceRef := Surface;
  View := TTyRenameView.Create(SurfaceRef);
  try
    Store.Open(FilePath('first.pas'));
    Response := OccurrenceResponse;
    AssertTrue('occurrences build an edit',
      TTyRenameEditBuilder.BuildEdit(Response, 'NewName', Store, Edit,
        Reason));
    View.Render(Edit, 'NewName');
    AssertEquals('the preview names the new identifier',
      Format(RenameHeadingFormat, ['NewName']), Surface.Rows[0]);
    AssertTrue('the first file names its version',
      Pos('first.pas', Surface.Rows[1]) > 0);
    AssertTrue('the first span shows its replacement',
      Surface.Rows.IndexOf('  "OldName" -> "NewName" at offset 7') > 0);
    AssertTrue('the second span shows its offset',
      Surface.Rows.IndexOf('  "OldName" -> "NewName" at offset 26') > 0);
    AssertEquals('the preview lists six rows', 6, Surface.Rows.Count);
    AssertTrue('the second file is previewed too',
      Pos('second.pas', Surface.Rows[4]) > 0);
  finally
    View.Free;
    Store.Free;
  end;
end;

initialization
  RegisterTest(TRenameTests);

end.
