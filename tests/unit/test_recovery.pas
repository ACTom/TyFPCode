unit test_recovery;

{$mode objfpc}{$H+}

interface

uses
  Classes, DateUtils, SysUtils, fpcunit, testregistry,
  tyfpcode.app.recovery, tyfpcode.core.document,
  tyfpcode.core.documentstore, tyfpcode.core.journal, test_support;

type
  TRecoveryTests = class(TTestCase)
  private
    FRoot: string;
    FState: string;
    FStore: TTyDocumentStore;
    function JournalFor(const ADocumentPath: string;
      const AText: string): string;
    function WriteSource(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnEmptyStateDirectoryYieldsNoRows;
    procedure AJournalOverAnUnchangedFileIsRecoverable;
    procedure AJournalMatchingDiskNeedsNoAction;
    procedure AJournalOverAChangedFileIsReportedAsChanged;
    procedure AFileRewrittenAtTheSameSizeIsStillReportedAsChanged;
    procedure AJournalOverAMissingFileIsReportedAsMissing;
    procedure TheRowCarriesSnapshotTimeAndLineDelta;
    procedure RecoverReplacesTheOpenDocumentAndLeavesItDirty;
    procedure RecoverNeverWritesTheFileOnDisk;
    procedure RecoverRefusesARowWhoseFileIsGone;
    procedure DiscardRemovesTheJournalAndLeavesTheFileAlone;
    procedure SaveElsewhereWritesTheJournalTextToTheGivenPath;
    procedure SaveElsewhereRefusesToOverwriteTheOriginal;
    procedure EveryStateCarriesItsOwnMessage;
  end;

implementation

const
  DiskText = 'unit first;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10;
  UnsavedText = 'unit first;'#13#10'interface'#13#10'implementation'#13#10#13#10'end.'#13#10;
  ChangedDiskText = 'unit first;'#13#10'interface'#13#10'uses SysUtils;'#13#10'implementation'#13#10'end.'#13#10;
  SameSizeDiskText = 'unit FIRST;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10;

procedure TRecoveryTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-recovery-');
  FState := IncludeTrailingPathDelimiter(FRoot) + 'state';
  FStore := TTyDocumentStore.Create;
end;

procedure TRecoveryTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FStore.Free;
  FStore := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the recovery temp directory is removed: ' + FailedPath,
    Removed);
end;

function TRecoveryTests.WriteSource(const AName, AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

function TRecoveryTests.JournalFor(const ADocumentPath: string;
  const AText: string): string;
var
  Document: TTyDocument;
  Journal: TTyJournal;
  Store: TTyDocumentStore;
begin
  Store := TTyDocumentStore.Create;
  Journal := TTyJournal.Create(FState);
  try
    Store.Open(ADocumentPath);
    Document := Store[0];
    Document.ReplaceText(UnicodeString(AText));
    Journal.NoteDocument(Document);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
  finally
    Journal.Free;
    Store.Free;
  end;
  Result := ExpandFileName(ADocumentPath);
end;

procedure TRecoveryTests.AnEmptyStateDirectoryYieldsNoRows;
var
  Model: TTyRecoveryModel;
begin
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertEquals('nothing to recover', 0, Model.RowCount);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.AJournalOverAnUnchangedFileIsRecoverable;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertEquals('one row', 1, Model.RowCount);
    AssertEquals('it names the document', ExpandFileName(Path),
      Model[0].DocumentPath);
    AssertEquals('the file is unchanged under it', Ord(trsFileUnchanged),
      Ord(Model[0].State));
    AssertTrue('and it is actionable', Model[0].NeedsAction);
    AssertEquals('it names the owning workspace', 'ws-test',
      Model[0].WorkspaceId);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.AJournalMatchingDiskNeedsNoAction;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  WriteTestFile(Path, RawByteString(UnsavedText));
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertEquals('the row is still listed', 1, Model.RowCount);
    AssertEquals('but it matches disk', Ord(trsIdentical),
      Ord(Model[0].State));
    AssertFalse('so it needs no action', Model[0].NeedsAction);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.AJournalOverAChangedFileIsReportedAsChanged;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  WriteTestFile(Path, RawByteString(ChangedDiskText));
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertEquals('the file moved underneath', Ord(trsFileChanged),
      Ord(Model[0].State));
    AssertTrue('and it needs action', Model[0].NeedsAction);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.AFileRewrittenAtTheSameSizeIsStillReportedAsChanged;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  AssertEquals('the rewrite keeps the file exactly as long',
    Length(DiskText), Length(SameSizeDiskText));
  WriteTestFile(Path, RawByteString(SameSizeDiskText));
  AssertEquals('push the stamp clear of the two second dos resolution', 0,
    FileSetDate(Path, DateTimeToFileDate(IncSecond(Now, 5))));
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertEquals('the stamp alone reports the change', Ord(trsFileChanged),
      Ord(Model[0].State));
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.AJournalOverAMissingFileIsReportedAsMissing;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  AssertTrue('remove the file', SysUtils.DeleteFile(Path));
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertEquals('the file is gone', Ord(trsFileMissing),
      Ord(Model[0].State));
    AssertTrue('and it needs action', Model[0].NeedsAction);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.TheRowCarriesSnapshotTimeAndLineDelta;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertTrue('the row carries a snapshot time',
      Model[0].SnapshotUnix > 0);
    AssertEquals('the unsaved text has one line more', 1,
      Model[0].LineDelta);
    AssertEquals('and they first differ at line 4', 4,
      Model[0].FirstDifferingLine);
    AssertTrue('the row carries the disk size',
      Model[0].DiskSizeBytes > 0);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.RecoverReplacesTheOpenDocumentAndLeavesItDirty;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  FStore.Open(Path);
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertTrue('recovering succeeds', Model.Recover(0, FStore));
    AssertEquals('the open document holds the unsaved text',
      UnicodeString(UnsavedText), FStore[0].Text);
    AssertTrue('and is left dirty for the user to save',
      FStore[0].Modified);
    AssertEquals('the row is gone from the model', 0, Model.RowCount);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.RecoverNeverWritesTheFileOnDisk;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  FStore.Open(Path);
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertTrue('recovering succeeds', Model.Recover(0, FStore));
    AssertEquals('the file on disk is byte-for-byte untouched',
      DiskText, string(ReadTestFile(Path)));
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.RecoverRefusesARowWhoseFileIsGone;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  AssertTrue('remove the file', SysUtils.DeleteFile(Path));
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertFalse('recovering a file that is not there is refused',
      Model.Recover(0, FStore));
    AssertEquals('the row survives so the user can save it elsewhere', 1,
      Model.RowCount);
    AssertEquals('and nothing was opened', 0, FStore.Count);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.DiscardRemovesTheJournalAndLeavesTheFileAlone;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertTrue('discarding succeeds', Model.Discard(0));
    AssertEquals('the row is gone', 0, Model.RowCount);
    AssertEquals('and the journal with it', 0,
      Length(TTyJournalScan.Scan(FState)));
    AssertEquals('the file on disk is untouched', DiskText,
      string(ReadTestFile(Path)));
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.SaveElsewhereWritesTheJournalTextToTheGivenPath;
var
  Model: TTyRecoveryModel;
  Path, Target: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  Target := IncludeTrailingPathDelimiter(FRoot) + 'rescued.pas';
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertTrue('saving elsewhere succeeds', Model.SaveElsewhere(0, Target));
    AssertTrue('the target exists', FileExists(Target));
    AssertEquals('and holds the unsaved text', UnsavedText,
      string(ReadTestFile(Target)));
    AssertEquals('the original is untouched', DiskText,
      string(ReadTestFile(Path)));
    AssertEquals('the row survives, because nothing was resolved', 1,
      Model.RowCount);
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.SaveElsewhereRefusesToOverwriteTheOriginal;
var
  Model: TTyRecoveryModel;
  Path: string;
begin
  Path := WriteSource('first.pas', DiskText);
  JournalFor(Path, UnsavedText);
  Model := TTyRecoveryModel.Create;
  try
    Model.Scan(FState, 'ws-test');
    AssertFalse('save elsewhere refuses the original path',
      Model.SaveElsewhere(0, Path));
    AssertEquals('the original is untouched', DiskText,
      string(ReadTestFile(Path)));
  finally
    Model.Free;
  end;
end;

procedure TRecoveryTests.EveryStateCarriesItsOwnMessage;
begin
  AssertEquals('a missing file has its own message',
    RecoveryMessageFileMissing, RecoveryStateMessage(trsFileMissing));
  AssertEquals('an unchanged file has its own message',
    RecoveryMessageFileUnchanged, RecoveryStateMessage(trsFileUnchanged));
  AssertEquals('a changed file has its own message',
    RecoveryMessageFileChanged, RecoveryStateMessage(trsFileChanged));
  AssertEquals('an identical journal has its own message',
    RecoveryMessageIdentical, RecoveryStateMessage(trsIdentical));
end;

initialization
  RegisterTest(TRecoveryTests);

end.
