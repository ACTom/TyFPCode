unit test_rename;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support, test_tree_support,
  tyfpcode.core.documentstore, tyfpcode.core.treesurface,
  tyfpcode.core.workspaceedit, tyfpcode.lang.protocol, tyfpcode.lang.rename,
  tyfpcode.ui.refactorpreview;

type
  TRenameTests = class(TTestCase)
  private
    FAskedPaths: TStringList;
    FRoot: string;
    function FilePath(const AName: string): string;
    function LineOf(const APath: string; AOffset: Integer): Integer;
    function OccurrenceResponse: TTyLangResponse;
    function SpanEdit(AOffset: Integer): TTyWorkspaceSpanEdit;
    function TwoFileEdit: TTyWorkspaceEdit;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure BuildListsEveryFileAndSpanThenCommits;
    procedure BuildRefusesAnInvalidNewName;
    procedure BuildRefusesAnUnknownOutcome;
    procedure BuildRefusesAnEmptyScope;
    procedure BuildRefusesASpanlessOccurrence;
    procedure BuildRefusesAPlaceThatHoldsAnotherText;
    procedure PreviewListsEveryFileAndSpan;
    procedure ThePreviewGroupsSpansByFile;
    procedure ASpanShowsItsLineAndBothNames;
    procedure ASpanNodeLeadsToItsLocation;
    procedure ASpanOfAnUnreadableFileHasNoLine;
  end;

implementation

const
  PreviewAlphaPath = 'D:\work\demo\alpha.pas';
  PreviewBetaPath = 'D:\work\demo\beta.pas';
  PreviewUnreadablePath = 'D:\work\demo\gone.pas';
  PreviewAlphaText = 'unit alpha;'#10'const OldName = 1;'#10 +
    'var X: Integer = OldName;'#10;

procedure TRenameTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('ty fpcode rename ');
  FAskedPaths := TStringList.Create;
end;

procedure TRenameTests.TearDown;
var
  FailedPath: string;
begin
  FreeAndNil(FAskedPaths);
  AssertTrue('The rename tree must be removable',
    RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TRenameTests.FilePath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
end;

function TRenameTests.LineOf(const APath: string; AOffset: Integer): Integer;
var
  Index: Integer;
  Text: string;
begin
  FAskedPaths.Add(APath);
  if APath = PreviewUnreadablePath then
    Exit(0);
  if APath = PreviewAlphaPath then
    Text := PreviewAlphaText
  else if FileExists(APath) then
    Text := string(ReadTestFile(APath))
  else
    Text := '';
  Result := 1;
  for Index := 1 to AOffset - 1 do
    if (Index <= Length(Text)) and (Text[Index] = #10) then
      Inc(Result);
end;

function TRenameTests.SpanEdit(AOffset: Integer): TTyWorkspaceSpanEdit;
begin
  Result.Offset := AOffset;
  Result.Length := 7;
  Result.ExpectedText := 'OldName';
  Result.Replacement := 'NewName';
end;

function TRenameTests.TwoFileEdit: TTyWorkspaceEdit;
begin
  Result := Default(TTyWorkspaceEdit);
  SetLength(Result.Files, 2);
  Result.Files[0].Path := PreviewAlphaPath;
  Result.Files[0].BaseVersion := 3;
  SetLength(Result.Files[0].Spans, 2);
  Result.Files[0].Spans[0] := SpanEdit(19);
  Result.Files[0].Spans[1] := SpanEdit(49);
  Result.Files[1].Path := PreviewBetaPath;
  Result.Files[1].BaseVersion := 0;
  SetLength(Result.Files[1].Spans, 1);
  Result.Files[1].Spans[0] := SpanEdit(7);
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

procedure TRenameTests.BuildRefusesAPlaceThatHoldsAnotherText;
var
  Edit: TTyWorkspaceEdit;
  Reason: String;
  Response: TTyLangResponse;
  Store: TTyDocumentStore;
begin
  WriteTestFile(FilePath('first.pas'),
    'const OldName = 1; const OLDNAME = 2;');
  WriteTestFile(FilePath('second.pas'), 'const OldName = 3;');
  Store := TTyDocumentStore.Create;
  try
    Response := OccurrenceResponse;
    AssertTrue('the same name in other letters is renamed',
      TTyRenameEditBuilder.BuildEdit(Response, 'NewName', Store, Edit,
        Reason));
    Response.Items[2].Column := 9;
    AssertFalse('a place beside the name refuses',
      TTyRenameEditBuilder.BuildEdit(Response, 'NewName', Store, Edit,
        Reason));
    AssertTrue('the reason names the file: ' + Reason,
      Pos('second.pas', Reason) > 0);
  finally
    Store.Free;
  end;
end;

procedure TRenameTests.PreviewListsEveryFileAndSpan;
var
  Edit: TTyWorkspaceEdit;
  Files: TTyTreeNodeIds;
  Reason: String;
  Response: TTyLangResponse;
  Store: TTyDocumentStore;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTyRefactorPreviewView;
begin
  WriteTestFile(FilePath('first.pas'),
    'const OldName = 1; const OldName = 2;');
  WriteTestFile(FilePath('second.pas'), 'const OldName = 3;');
  Store := TTyDocumentStore.Create;
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyRefactorPreviewView.Create(SurfaceRef);
  try
    Store.Open(FilePath('first.pas'));
    Response := OccurrenceResponse;
    AssertTrue('occurrences build an edit',
      TTyRenameEditBuilder.BuildEdit(Response, 'NewName', Store, Edit,
        Reason));
    View.Render(Edit, 'NewName', @LineOf);
    AssertEquals('two files and three spans', 5, Surface.Count);
    Files := Surface.ChildrenOf(TyNoTreeNode);
    AssertEquals('the preview lists both files', 2, Length(Files));
    AssertTrue('the first file comes first: ' + Surface.TextOf(Files[0]),
      Pos('first.pas', Surface.TextOf(Files[0])) = 1);
    AssertTrue('the second file is previewed too: ' +
      Surface.TextOf(Files[1]),
      Pos('second.pas', Surface.TextOf(Files[1])) = 1);
    AssertEquals('every span of the first file lists', 2,
      Length(Surface.ChildrenOf(Files[0])));
    AssertEquals('the span reads its line and both names',
      '1: OldName -> NewName',
      Surface.TextOf(Surface.ChildrenOf(Files[1])[0]));
    AssertEquals('render is one update', 1, Surface.UpdateCount);
    AssertEquals('and it is closed', 0, Surface.UpdateDepth);
  finally
    View.Free;
    SurfaceRef := nil;
    Store.Free;
  end;
end;

procedure TRenameTests.ThePreviewGroupsSpansByFile;
var
  Alpha, Beta: TTyTreeNodeId;
  Files: TTyTreeNodeIds;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTyRefactorPreviewView;
begin
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyRefactorPreviewView.Create(SurfaceRef);
  try
    View.Render(TwoFileEdit, 'NewName', @LineOf);
    Files := Surface.ChildrenOf(TyNoTreeNode);
    AssertEquals('one node per file', 2, Length(Files));
    Alpha := Files[0];
    Beta := Files[1];
    AssertEquals('a file reads name, folder and span count',
      'alpha.pas  D:\work\demo  2', Surface.TextOf(Alpha));
    AssertEquals('the second file counts its own spans',
      'beta.pas  D:\work\demo  1', Surface.TextOf(Beta));
    AssertTrue('a file node is expanded', Surface.ExpandedOf(Alpha));
    AssertTrue('so is the second', Surface.ExpandedOf(Beta));
    AssertEquals('a file node shows a file icon', 'file-code',
      Surface.IconOf(Alpha));
    AssertEquals('the spans sit under their file', 2,
      Length(Surface.ChildrenOf(Alpha)));
    AssertEquals('one span under the second file', 1,
      Length(Surface.ChildrenOf(Beta)));
    View.Render(Default(TTyWorkspaceEdit), 'NewName', @LineOf);
    AssertEquals('an edit without files says so', 1, Surface.Count);
    AssertTrue('naming the new name: ' + Surface.TextOf(0),
      Pos('NewName', Surface.TextOf(0)) > 0);
  finally
    View.Free;
    SurfaceRef := nil;
  end;
end;

procedure TRenameTests.ASpanShowsItsLineAndBothNames;
var
  Spans: TTyTreeNodeIds;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTyRefactorPreviewView;
begin
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyRefactorPreviewView.Create(SurfaceRef);
  try
    View.Render(TwoFileEdit, 'NewName', @LineOf);
    AssertEquals('both files render', 2,
      Length(Surface.ChildrenOf(TyNoTreeNode)));
    Spans := Surface.ChildrenOf(Surface.ChildrenOf(TyNoTreeNode)[0]);
    AssertEquals('with the spans of the first', 2, Length(Spans));
    AssertEquals('the first span is on line 2', '2: OldName -> NewName',
      Surface.TextOf(Spans[0]));
    AssertEquals('the second span is on line 3', '3: OldName -> NewName',
      Surface.TextOf(Spans[1]));
    AssertTrue('the line comes from the file of the span',
      FAskedPaths.IndexOf(PreviewAlphaPath) >= 0);
    AssertTrue('and from the second file for its span',
      FAskedPaths.IndexOf(PreviewBetaPath) >= 0);
  finally
    View.Free;
    SurfaceRef := nil;
  end;
end;

procedure TRenameTests.ASpanNodeLeadsToItsLocation;
var
  Alpha: TTyTreeNodeId;
  Offset: Integer;
  Path: string;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTyRefactorPreviewView;
begin
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyRefactorPreviewView.Create(SurfaceRef);
  try
    View.Render(TwoFileEdit, 'NewName', @LineOf);
    AssertEquals('both files render', 2,
      Length(Surface.ChildrenOf(TyNoTreeNode)));
    Alpha := Surface.ChildrenOf(TyNoTreeNode)[0];
    AssertEquals('with the spans of the first', 2,
      Length(Surface.ChildrenOf(Alpha)));
    AssertTrue('a span node leads somewhere',
      View.TryLocationForNode(Surface.ChildrenOf(Alpha)[1], Path, Offset));
    AssertEquals('to the file of its span', PreviewAlphaPath, Path);
    AssertEquals('at the offset of its span', 49, Offset);
    AssertTrue('the span of the second file leads there too',
      View.TryLocationForNode(Surface.ChildrenOf(
        Surface.ChildrenOf(TyNoTreeNode)[1])[0], Path, Offset));
    AssertEquals('to the second file', PreviewBetaPath, Path);
    AssertEquals('at its offset', 7, Offset);
    AssertFalse('a file node leads nowhere',
      View.TryLocationForNode(Alpha, Path, Offset));
    AssertFalse('nor does a node that is not there',
      View.TryLocationForNode(Surface.Count, Path, Offset));
  finally
    View.Free;
    SurfaceRef := nil;
  end;
end;

procedure TRenameTests.ASpanOfAnUnreadableFileHasNoLine;
var
  Edit: TTyWorkspaceEdit;
  Offset: Integer;
  Path: string;
  Spans: TTyTreeNodeIds;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTyRefactorPreviewView;
begin
  Edit := TwoFileEdit;
  Edit.Files[1].Path := PreviewUnreadablePath;
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTyRefactorPreviewView.Create(SurfaceRef);
  try
    View.Render(Edit, 'NewName', @LineOf);
    AssertEquals('both files render', 2,
      Length(Surface.ChildrenOf(TyNoTreeNode)));
    Spans := Surface.ChildrenOf(Surface.ChildrenOf(TyNoTreeNode)[1]);
    AssertEquals('the unreadable file keeps its span', 1, Length(Spans));
    AssertEquals('which shows no line', '?: OldName -> NewName',
      Surface.TextOf(Spans[0]));
    AssertFalse('and leads nowhere',
      View.TryLocationForNode(Spans[0], Path, Offset));
    AssertTrue('a readable span still leads to its location',
      View.TryLocationForNode(Surface.ChildrenOf(
        Surface.ChildrenOf(TyNoTreeNode)[0])[0], Path, Offset));
  finally
    View.Free;
    SurfaceRef := nil;
  end;
end;

initialization
  RegisterTest(TRenameTests);

end.
