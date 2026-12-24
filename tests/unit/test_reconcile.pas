unit test_reconcile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.document, tyfpcode.core.encodings,
  tyfpcode.multiview.reconcile;

type
  TReconcileTests = class(TTestCase)
  private
    FTempDir: string;
    FReconciler: TTyReconciler;
    function TempPath(const AName: string): string;
    function ReadDiskBytes(const APath: string): RawByteString;
    procedure WriteDiskBytes(const APath: string;
      const ABytes: RawByteString);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure CleanRemoteAppliesWithoutMarkers;
    procedure AGbkFileKeepsTheTextFromTheDisk;
    procedure ARemoteTextInAnotherEncodingIsAConflict;
    procedure OverlappingEditsConflictNamingBothSides;
    procedure CancelLeavesAllThreeSidesUntouched;
    procedure CommitConvergesVersionAndBaseline;
    procedure CleanDocumentKeepsExplicitReload;
    procedure ConflictCommitRefusesWithoutWriting;
    procedure DeletionsOnBothSidesBothApply;
    procedure ALocalDeletionSurvivesARemoteOne;
    procedure SidesOfEqualLengthAlignByLine;
    procedure AnInsertFarAboveARemoteChangeMerges;
    procedure AConflictNamesItsLineInTheLocalText;
    procedure AnIdenticalChangeOnBothSidesMerges;
    procedure AnEditBeyondTheDiffBudgetConflicts;
  end;

implementation

const
  OverlapBase = 'program sample;'#10'const N = 1;'#10'end.'#10;
  OverlapLocal = 'program sample;'#10'const N = 2;'#10'end.'#10;
  OverlapRemote = 'program sample;'#10'const N = 3;'#10'end.'#10;

procedure TReconcileTests.SetUp;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('tyfpcode-reconcile-');
  FReconciler := TTyReconciler.Create;
end;

procedure TReconcileTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FReconciler.Free;
  FReconciler := nil;
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the reconcile test tree is removed: ' + FailedPath, Removed);
end;

function TReconcileTests.TempPath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) + AName;
end;

function TReconcileTests.ReadDiskBytes(const APath: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Stream.Size > 0 then
      Stream.ReadBuffer(Result[1], Stream.Size);
  finally
    Stream.Free;
  end;
end;

procedure TReconcileTests.WriteDiskBytes(const APath: string;
  const ABytes: RawByteString);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(ABytes) > 0 then
      Stream.WriteBuffer(ABytes[1], Length(ABytes));
  finally
    Stream.Free;
  end;
end;

procedure TReconcileTests.CleanRemoteAppliesWithoutMarkers;
var
  BaseBytes, RemoteBytes: RawByteString;
  Document: TTyDocument;
  PathName: string;
  Outcome: TTyReconcileResult;
begin
  PathName := TempPath('clean.txt');
  BaseBytes := 'alpha'#10'beta'#10'gamma'#10;
  RemoteBytes := 'alpha'#10'beta'#10'gamma'#10'delta'#10;
  WriteDiskBytes(PathName, BaseBytes);
  Document := TTyDocument.Load(PathName);
  try
    WriteDiskBytes(PathName, RemoteBytes);
    Outcome := FReconciler.Reconcile(Document, BaseBytes, RemoteBytes);
    AssertEquals('a clean remote apply merges', Ord(rsMerged),
      Ord(Outcome.Status));
    AssertEquals('a clean remote apply raises no hunks', 0,
      Length(Outcome.Hunks));
    AssertTrue('a clean remote apply carries the remote text',
      Outcome.MergedText =
        UnicodeString('alpha'#10'beta'#10'gamma'#10'delta'#10));
    AssertTrue('a clean remote apply plants no markers',
      Pos('<<<<<<<', string(Outcome.MergedText)) = 0);
  finally
    Document.Free;
  end;
end;

procedure TReconcileTests.AGbkFileKeepsTheTextFromTheDisk;
const
  Chinese: RawByteString = #$D6#$D0#$CE#$C4;
var
  BaseBytes, RemoteBytes: RawByteString;
  Document: TTyDocument;
  Outcome: TTyReconcileResult;
begin
  SetFallbackCodePage(936);
  try
    BaseBytes := 'one ' + Chinese + #10'two'#10'three'#10;
    RemoteBytes := BaseBytes + 'four ' + Chinese + #10;
    WriteDiskBytes(TempPath('gbk.txt'), BaseBytes);
    Document := TTyDocument.Load(TempPath('gbk.txt'));
    try
      Document.ReplaceText(UTF8Decode('one 中文'#10'zwei'#10'three'#10));
      Outcome := FReconciler.Reconcile(Document, BaseBytes, RemoteBytes);
      AssertEquals('it merges', Ord(rsMerged), Ord(Outcome.Status));
      AssertEquals('with every character', 'one 中文'#10'zwei'#10 +
        'three'#10'four 中文'#10, UTF8Encode(Outcome.MergedText));
    finally
      Document.Free;
    end;
  finally
    SetFallbackCodePage(0);
  end;
end;

procedure TReconcileTests.ARemoteTextInAnotherEncodingIsAConflict;
var
  Document: TTyDocument;
  Outcome: TTyReconcileResult;
begin
  WriteDiskBytes(TempPath('utf8.txt'), 'one 中文'#10);
  Document := TTyDocument.Load(TempPath('utf8.txt'));
  try
    Outcome := FReconciler.Reconcile(Document, 'one 中文'#10,
      'one '#$D6#$D0#$CE#$C4#10);
    AssertEquals('it is not guessed at', Ord(rsConflict),
      Ord(Outcome.Status));
    AssertEquals('and says why', 1, Length(Outcome.Hunks));
  finally
    Document.Free;
  end;
end;

procedure TReconcileTests.OverlappingEditsConflictNamingBothSides;
var
  BaseBytes, RemoteBytes: RawByteString;
  Document: TTyDocument;
  PathName: string;
  Outcome: TTyReconcileResult;
begin
  PathName := TempPath('overlap.txt');
  BaseBytes := OverlapBase;
  RemoteBytes := OverlapRemote;
  WriteDiskBytes(PathName, BaseBytes);
  Document := TTyDocument.Load(PathName);
  try
    Document.ReplaceText(OverlapLocal);
    WriteDiskBytes(PathName, RemoteBytes);
    Outcome := FReconciler.Reconcile(Document, BaseBytes, RemoteBytes);
    AssertEquals('overlapping edits conflict', Ord(rsConflict),
      Ord(Outcome.Status));
    AssertEquals('overlapping edits yield one hunk', 1,
      Length(Outcome.Hunks));
    AssertEquals('the hunk names the line', 2, Outcome.Hunks[0].Line);
    AssertTrue('the hunk names the base',
      Outcome.Hunks[0].Base = UnicodeString('const N = 1;'));
    AssertTrue('the hunk names the local edit',
      Outcome.Hunks[0].Local = UnicodeString('const N = 2;'));
    AssertTrue('the hunk names the remote edit',
      Outcome.Hunks[0].Remote = UnicodeString('const N = 3;'));
    AssertTrue('the hunk names the reason',
      Outcome.Hunks[0].Reason = UnicodeString('overlapping-edit'));
    AssertTrue('a conflict emits no merged text',
      Outcome.MergedText = UnicodeString(''));
  finally
    Document.Free;
  end;
end;

procedure TReconcileTests.CancelLeavesAllThreeSidesUntouched;
var
  BaseBytes, DiskBefore: RawByteString;
  Document: TTyDocument;
  PathName: string;
  TextBefore: UnicodeString;
  VersionBefore: QWord;
  Outcome: TTyReconcileResult;
begin
  PathName := TempPath('cancel.txt');
  BaseBytes := OverlapBase;
  WriteDiskBytes(PathName, BaseBytes);
  Document := TTyDocument.Load(PathName);
  try
    Document.ReplaceText(OverlapLocal);
    WriteDiskBytes(PathName, OverlapRemote);
    TextBefore := Document.Text;
    VersionBefore := Document.Version;
    DiskBefore := ReadDiskBytes(PathName);
    Outcome := FReconciler.Cancel;
    AssertEquals('cancel reports cancellation', Ord(rsCancelled),
      Ord(Outcome.Status));
    AssertTrue('cancel keeps the local text',
      Document.Text = TextBefore);
    AssertTrue('cancel keeps the version',
      Document.Version = VersionBefore);
    AssertTrue('cancel keeps the disk bytes',
      ReadDiskBytes(PathName) = DiskBefore);
    AssertTrue('cancel leaves the external change reported',
      Document.ExternallyChanged);
  finally
    Document.Free;
  end;
end;

procedure TReconcileTests.CommitConvergesVersionAndBaseline;
var
  BaseBytes, RemoteBytes: RawByteString;
  Document: TTyDocument;
  ExpectedText: UnicodeString;
  PathName: string;
  Outcome: TTyReconcileResult;
  VersionBeforeCommit: QWord;
begin
  PathName := TempPath('disjoint.txt');
  BaseBytes := 'one'#10'two'#10'three'#10'four'#10'five'#10;
  RemoteBytes := 'one'#10'two'#10'three'#10'FOUR'#10'five'#10;
  ExpectedText :=
    UnicodeString('one'#10'TWO'#10'three'#10'FOUR'#10'five'#10);
  WriteDiskBytes(PathName, BaseBytes);
  Document := TTyDocument.Load(PathName);
  try
    Document.ReplaceText(
      UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
    WriteDiskBytes(PathName, RemoteBytes);
    Outcome := FReconciler.Reconcile(Document, BaseBytes, RemoteBytes);
    AssertEquals('disjoint edits merge', Ord(rsMerged),
      Ord(Outcome.Status));
    AssertTrue('the merge carries both edits',
      Outcome.MergedText = ExpectedText);
    VersionBeforeCommit := Document.Version;
    FReconciler.Commit(Document, Outcome);
    AssertTrue('commit converges the version',
      Document.Version = VersionBeforeCommit + 1);
    AssertFalse('commit clears the modified flag', Document.Modified);
    AssertFalse('commit re-baselines the disk',
      Document.ExternallyChanged);
    AssertTrue('commit converges the text',
      Document.Text = ExpectedText);
    AssertTrue('commit converges the disk',
      ReadDiskBytes(PathName) =
        RawByteString('one'#10'TWO'#10'three'#10'FOUR'#10'five'#10));
  finally
    Document.Free;
  end;
end;

procedure TReconcileTests.CleanDocumentKeepsExplicitReload;
var
  BaseBytes, RemoteBytes: RawByteString;
  Document: TTyDocument;
  PathName: string;
begin
  PathName := TempPath('reload.txt');
  BaseBytes := 'alpha'#10'beta'#10;
  RemoteBytes := 'alpha'#10'beta'#10'gamma'#10;
  WriteDiskBytes(PathName, BaseBytes);
  Document := TTyDocument.Load(PathName);
  try
    WriteDiskBytes(PathName, RemoteBytes);
    AssertFalse('a clean document carries no local edits',
      Document.Modified);
    AssertFalse('a clean document never reconciles',
      FReconciler.NeedsReconciliation(Document));
    Document.Reload;
    AssertTrue('a clean document reloads the remote text',
      Document.Text = UnicodeString('alpha'#10'beta'#10'gamma'#10));
    AssertFalse('the reload re-baselines the disk',
      Document.ExternallyChanged);
    Document.ReplaceText(UnicodeString('alpha'#10'BETA'#10'gamma'#10));
    WriteDiskBytes(PathName, 'alpha'#10'beta'#10'GAMMA'#10);
    AssertTrue('a dirty document with an external change reconciles',
      FReconciler.NeedsReconciliation(Document));
  finally
    Document.Free;
  end;
end;

procedure TReconcileTests.ConflictCommitRefusesWithoutWriting;
var
  BaseBytes, DiskBefore: RawByteString;
  Document: TTyDocument;
  PathName: string;
  LocalText: UnicodeString;
  Outcome: TTyReconcileResult;
  Refused: Boolean;
  RefusalText: string;
  VersionBefore: QWord;
begin
  PathName := TempPath('refuse.txt');
  BaseBytes := OverlapBase;
  WriteDiskBytes(PathName, BaseBytes);
  Document := TTyDocument.Load(PathName);
  try
    Document.ReplaceText(OverlapLocal);
    LocalText := Document.Text;
    VersionBefore := Document.Version;
    WriteDiskBytes(PathName, OverlapRemote);
    DiskBefore := ReadDiskBytes(PathName);
    Outcome := FReconciler.Reconcile(Document, BaseBytes, OverlapRemote);
    Refused := False;
    RefusalText := '';
    try
      FReconciler.Commit(Document, Outcome);
    except
      on E: Exception do
      begin
        Refused := True;
        RefusalText := E.Message;
      end;
    end;
    AssertTrue('committing a conflict refuses', Refused);
    AssertTrue('the refusal names the missing merge',
      Pos('merged', RefusalText) > 0);
    AssertTrue('the refusal keeps the local text',
      Document.Text = LocalText);
    AssertTrue('the refusal keeps the version',
      Document.Version = VersionBefore);
    AssertTrue('the refusal keeps the disk bytes',
      ReadDiskBytes(PathName) = DiskBefore);
  finally
    Document.Free;
  end;
end;

procedure TReconcileTests.DeletionsOnBothSidesBothApply;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.ReconcileTexts(
    UnicodeString('a'#10'b'#10'c'#10'd'#10'e'#10),
    UnicodeString('a'#10'c'#10'd'#10'e'#10),
    UnicodeString('a'#10'b'#10'c'#10'e'#10));
  AssertEquals('deletions on distinct lines merge', Ord(rsMerged),
    Ord(Outcome.Status));
  AssertEquals('both deletions apply', 'a'#10'c'#10'e'#10,
    string(Outcome.MergedText));
end;

procedure TReconcileTests.ALocalDeletionSurvivesARemoteOne;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.ReconcileTexts(
    UnicodeString('a'#10'b'#10'c'#10'd'#10),
    UnicodeString('a'#10'b'#10'c'#10),
    UnicodeString('a'#10'c'#10'd'#10));
  AssertEquals('deletions on distinct lines merge', Ord(rsMerged),
    Ord(Outcome.Status));
  AssertEquals('the local deletion stays deleted', 'a'#10'c'#10,
    string(Outcome.MergedText));
end;

procedure TReconcileTests.SidesOfEqualLengthAlignByLine;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.ReconcileTexts(
    UnicodeString('a'#10'b'#10'c'#10'd'#10),
    UnicodeString('a'#10'c'#10'd'#10'x'#10),
    UnicodeString('a'#10'b'#10'd'#10'd'#10));
  AssertEquals('aligned edits on distinct lines merge', Ord(rsMerged),
    Ord(Outcome.Status));
  AssertEquals('every edit of both sides applies', 'a'#10'd'#10'd'#10'x'#10,
    string(Outcome.MergedText));
end;

procedure TReconcileTests.AnInsertFarAboveARemoteChangeMerges;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.ReconcileTexts(
    UnicodeString('l1'#10'l2'#10'l3'#10'l4'#10'l5'#10'l6'#10'l7'#10'l8'#10),
    UnicodeString('l1'#10'new'#10'l2'#10'l3'#10'l4'#10'l5'#10'l6'#10'l7'#10 +
      'l8'#10),
    UnicodeString('l1'#10'l2'#10'l3'#10'l4'#10'l5'#10'l6'#10'L7'#10'l8'#10));
  AssertEquals('an insert far above a remote change merges', Ord(rsMerged),
    Ord(Outcome.Status));
  AssertEquals('the insert and the remote change both apply',
    'l1'#10'new'#10'l2'#10'l3'#10'l4'#10'l5'#10'l6'#10'L7'#10'l8'#10,
    string(Outcome.MergedText));
end;

procedure TReconcileTests.AConflictNamesItsLineInTheLocalText;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.ReconcileTexts(
    UnicodeString('a'#10'b'#10'c'#10'd'#10'e'#10'f'#10),
    UnicodeString('a'#10'x'#10'b'#10'c'#10'd'#10'L'#10'f'#10),
    UnicodeString('a'#10'b'#10'd'#10'R'#10'f'#10));
  AssertEquals('two edits of one line conflict', Ord(rsConflict),
    Ord(Outcome.Status));
  AssertEquals('only the clashing line conflicts', 1, Length(Outcome.Hunks));
  AssertEquals('the conflict names its line in the local text', 6,
    Outcome.Hunks[0].Line);
  AssertEquals('the hunk names the base', 'e', string(Outcome.Hunks[0].Base));
  AssertEquals('the hunk names the local edit', 'L',
    string(Outcome.Hunks[0].Local));
  AssertEquals('the hunk names the remote edit', 'R',
    string(Outcome.Hunks[0].Remote));
  AssertEquals('a conflict emits no merged text', '',
    string(Outcome.MergedText));
end;

procedure TReconcileTests.AnIdenticalChangeOnBothSidesMerges;
var
  Outcome: TTyReconcileResult;
begin
  Outcome := FReconciler.ReconcileTexts(
    UnicodeString('a'#10'b'#10'c'#10'd'#10'e'#10'f'#10),
    UnicodeString('a'#10'c'#10'd'#10'e'#10'F'#10),
    UnicodeString('a'#10'c'#10'D'#10'e'#10'f'#10));
  AssertEquals('the same deletion on both sides merges', Ord(rsMerged),
    Ord(Outcome.Status));
  AssertEquals('the shared deletion applies once with both other edits',
    'a'#10'c'#10'D'#10'e'#10'F'#10, string(Outcome.MergedText));
end;

procedure TReconcileTests.AnEditBeyondTheDiffBudgetConflicts;
var
  BaseText, LocalText, RemoteText: UnicodeString;
  Index: Integer;
  Outcome: TTyReconcileResult;
begin
  BaseText := '';
  LocalText := '';
  RemoteText := '';
  for Index := 1 to 1300 do
  begin
    BaseText := BaseText + UnicodeString('line ' + IntToStr(Index)) + #10;
    if (Index >= 2) and (Index <= 1201) then
      LocalText := LocalText + UnicodeString('mine ' + IntToStr(Index)) + #10
    else
      LocalText := LocalText + UnicodeString('line ' + IntToStr(Index)) + #10;
    if Index = 1300 then
      RemoteText := RemoteText + UnicodeString('theirs') + #10
    else
      RemoteText := RemoteText + UnicodeString('line ' + IntToStr(Index)) + #10;
  end;
  Outcome := FReconciler.ReconcileTexts(BaseText, LocalText, RemoteText);
  AssertEquals('a side too large to diff conflicts', Ord(rsConflict),
    Ord(Outcome.Status));
  AssertEquals('the over-budget conflict is one hunk', 1,
    Length(Outcome.Hunks));
  AssertEquals('the over-budget conflict names the first local edit', 2,
    Outcome.Hunks[0].Line);
  AssertEquals('the over-budget conflict names its reason',
    'diff-budget-exceeded', string(Outcome.Hunks[0].Reason));
  AssertEquals('a conflict emits no merged text', '',
    string(Outcome.MergedText));
end;

initialization
  RegisterTest(TReconcileTests);

end.
