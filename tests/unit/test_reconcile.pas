unit test_reconcile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.core.document, tyfpcode.multiview.reconcile;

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
    procedure OverlappingEditsConflictNamingBothSides;
    procedure CancelLeavesAllThreeSidesUntouched;
    procedure CommitConvergesVersionAndBaseline;
    procedure CleanDocumentKeepsExplicitReload;
    procedure ConflictCommitRefusesWithoutWriting;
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

initialization
  RegisterTest(TReconcileTests);

end.
