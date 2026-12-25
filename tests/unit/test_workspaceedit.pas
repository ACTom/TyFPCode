unit test_workspaceedit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.documentstore, tyfpcode.core.encodings,
  tyfpcode.core.workspaceedit;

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
    procedure AFileThatCannotBeWrittenTakesAllTheOthersBack;
    procedure UndoLeavesAFileSomebodyChanged;
    procedure AnEditKeepsTheEncodingAndMixedLineEnds;
    procedure AnEditTakesTheLineEndsOfItsFile;
    procedure ManySpansAreSplicedInTheirOrder;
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

procedure TWorkspaceEditTests.AFileThatCannotBeWrittenTakesAllTheOthersBack;
var
  Edit: TTyWorkspaceEdit;
  Reason: string;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('one.pas'), 'alpha');
  WriteTestFile(FilePath('two.pas'), 'alpha'#$E9);
  SetFallbackCodePage(1252);
  Edit := Default(TTyWorkspaceEdit);
  SetLength(Edit.Files, 2);
  Edit.Files[0].Path := FilePath('one.pas');
  SetLength(Edit.Files[0].Spans, 1);
  Edit.Files[0].Spans[0] := SpanEdit(1, 5, 'alpha', #$4E2D);
  Edit.Files[1].Path := FilePath('two.pas');
  SetLength(Edit.Files[1].Spans, 1);
  Edit.Files[1].Spans[0] := SpanEdit(1, 5, 'alpha', #$4E2D);
  Transaction := TTyWorkspaceEditTransaction.Create(nil);
  try
    AssertFalse('the edit fails', Transaction.Commit(Edit, Reason));
    AssertTrue('the reason names the encoding: ' + Reason,
      Pos('Windows-1252', Reason) > 0);
    AssertEquals('the first file is back', 'alpha',
      ReadTestFile(FilePath('one.pas')));
    AssertFalse('there is nothing to undo', Transaction.Committed);
  finally
    Transaction.Free;
    SetFallbackCodePage(0);
  end;
end;

procedure TWorkspaceEditTests.UndoLeavesAFileSomebodyChanged;
var
  Edit: TTyWorkspaceEdit;
  Left: TStringArray;
  Reason: string;
  Store: TTyDocumentStore;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('open.pas'), 'alpha');
  WriteTestFile(FilePath('one.pas'), 'alpha');
  WriteTestFile(FilePath('two.pas'), 'alpha');
  Store := TTyDocumentStore.Create;
  Transaction := TTyWorkspaceEditTransaction.Create(Store);
  try
    Store.Open(FilePath('open.pas'));
    Edit := Default(TTyWorkspaceEdit);
    SetLength(Edit.Files, 3);
    Edit.Files[0].Path := FilePath('open.pas');
    SetLength(Edit.Files[0].Spans, 1);
    Edit.Files[0].Spans[0] := SpanEdit(1, 5, 'alpha', 'beta');
    Edit.Files[1].Path := FilePath('one.pas');
    SetLength(Edit.Files[1].Spans, 1);
    Edit.Files[1].Spans[0] := SpanEdit(1, 5, 'alpha', 'beta');
    Edit.Files[2].Path := FilePath('two.pas');
    SetLength(Edit.Files[2].Spans, 1);
    Edit.Files[2].Spans[0] := SpanEdit(1, 5, 'alpha', 'beta');
    AssertTrue('the edit is made', Transaction.Commit(Edit, Reason));
    WriteTestFile(FilePath('two.pas'), 'gamma');
    AssertTrue('it is undone', Transaction.Undo(Left, Reason));
    AssertTrue('the open file', Store[0].Text = 'alpha');
    AssertEquals('the closed file', 'alpha',
      ReadTestFile(FilePath('one.pas')));
    AssertEquals('the changed file stays', 'gamma',
      ReadTestFile(FilePath('two.pas')));
    AssertEquals('one is left', 1, Length(Left));
    AssertEquals('and named', FilePath('two.pas'), Left[0]);
  finally
    Transaction.Free;
    Store.Free;
  end;
end;

procedure TWorkspaceEditTests.AnEditKeepsTheEncodingAndMixedLineEnds;
var
  Bytes: RawByteString;
  Edit: TTyWorkspaceEdit;
  Reason: string;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('gbk.pas'), #$D6#$D0#13#10'alpha'#10);
  SetFallbackCodePage(CodePageGbk);
  Edit := Default(TTyWorkspaceEdit);
  SetLength(Edit.Files, 1);
  Edit.Files[0].Path := FilePath('gbk.pas');
  SetLength(Edit.Files[0].Spans, 1);
  Edit.Files[0].Spans[0] := SpanEdit(4, 5, 'alpha', #$6587);
  Transaction := TTyWorkspaceEditTransaction.Create(nil);
  try
    AssertTrue('the edit is made', Transaction.Commit(Edit, Reason));
    Bytes := ReadTestFile(FilePath('gbk.pas'));
    AssertEquals('the length', 7, Length(Bytes));
    AssertEquals('GBK and both line ends stay', 0, CompareByte(Bytes[1],
      PAnsiChar(#$D6#$D0#13#10#$CE#$C4#10)^, 7));
  finally
    Transaction.Free;
    SetFallbackCodePage(0);
  end;
end;

procedure TWorkspaceEditTests.AnEditTakesTheLineEndsOfItsFile;
var
  Edit: TTyWorkspaceEdit;
  Reason: string;
  Transaction: TTyWorkspaceEditTransaction;
begin
  WriteTestFile(FilePath('crlf.pas'), 'one'#13#10'alpha'#13#10);
  Edit := Default(TTyWorkspaceEdit);
  SetLength(Edit.Files, 1);
  Edit.Files[0].Path := FilePath('crlf.pas');
  SetLength(Edit.Files[0].Spans, 1);
  Edit.Files[0].Spans[0] := SpanEdit(6, 5, 'alpha', 'two'#10'three');
  Transaction := TTyWorkspaceEditTransaction.Create(nil);
  try
    AssertTrue('the edit is made', Transaction.Commit(Edit, Reason));
    AssertEquals('no line of another kind comes in',
      'one'#13#10'two'#13#10'three'#13#10,
      ReadTestFile(FilePath('crlf.pas')));
  finally
    Transaction.Free;
  end;
end;

procedure TWorkspaceEditTests.ManySpansAreSplicedInTheirOrder;
const
  Count = 20000;
var
  Edit: TTyWorkspaceEdit;
  Index: Integer;
  Reason, Text: string;
  Since: QWord;
  Transaction: TTyWorkspaceEditTransaction;
begin
  Text := '';
  for Index := 1 to Count do
    Text := Text + 'ab ';
  WriteTestFile(FilePath('many.pas'), Text);
  Edit := Default(TTyWorkspaceEdit);
  SetLength(Edit.Files, 1);
  Edit.Files[0].Path := FilePath('many.pas');
  SetLength(Edit.Files[0].Spans, Count);
  for Index := 0 to Count - 1 do
    Edit.Files[0].Spans[Count - 1 - Index] := SpanEdit(Index * 3 + 1, 2,
      'ab', 'xyz');
  Since := GetTickCount64;
  Transaction := TTyWorkspaceEditTransaction.Create(nil);
  try
    AssertTrue('the edit is made', Transaction.Commit(Edit, Reason));
  finally
    Transaction.Free;
  end;
  Since := GetTickCount64 - Since;
  Text := ReadTestFile(FilePath('many.pas'));
  AssertEquals('the length', Count * 4, Length(Text));
  AssertEquals('the start', 'xyz xyz ', Copy(Text, 1, 8));
  AssertEquals('the end', ' xyz ', Copy(Text, Length(Text) - 4, 5));
  AssertTrue(Format('it takes %d ms', [Since]), Since < 1000);
end;

initialization
  RegisterTest(TWorkspaceEditTests);

end.
