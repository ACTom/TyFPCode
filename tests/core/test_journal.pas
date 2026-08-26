unit test_journal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.core.journal, test_support;

type
  TJournalTests = class(TTestCase)
  private
    FRoot: string;
    FState: string;
    FStore: TTyDocumentStore;
    function WriteSource(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ACleanDocumentWritesNoJournal;
    procedure ADirtyDocumentWritesOneJournalAfterTheDebounce;
    procedure TheJournalCarriesTheDocumentPathAndItsUnsavedText;
    procedure ASecondFlushWithinTheDebounceWritesNothingNew;
    procedure DiscardingRemovesTheJournalFile;
    procedure TwoDirtyDocumentsGetTwoJournals;
    procedure ScanFindsAnOrphanedJournalAndReadsItsPath;
    procedure ScanIgnoresADirectoryWithNoJournals;
    procedure ScanSkipsAFileThatIsNotAJournal;
    procedure AJournalRoundTripsTextOutsideAscii;
    procedure AnEmptiedDocumentStillWritesAJournal;
    procedure TheJournalRecordsTheDiskBaselineItWasWrittenAgainst;
    procedure PollingWithNoNewEditRewritesNothing;
    procedure AnEditAfterTheDebounceIsWrittenAgain;
  end;

implementation

const
  FirstText = 'unit first;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10;
  SecondText = 'unit second;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10;
  EditedText = 'unit first;'#13#10'interface'#13#10'implementation'#13#10#13#10'end.'#13#10;

procedure TJournalTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-journal-');
  FState := IncludeTrailingPathDelimiter(FRoot) + 'state';
  FStore := TTyDocumentStore.Create;
end;

procedure TJournalTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FStore.Free;
  FStore := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the journal temp directory is removed: ' + FailedPath,
    Removed);
end;

function TJournalTests.WriteSource(const AName, AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TJournalTests.ACleanDocumentWritesNoJournal;
var
  Journal: TTyJournal;
  Path: string;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    AssertEquals('a clean document is not pending', 0,
      Journal.PendingCount);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
    AssertEquals('and writes no journal', 0,
      Length(TTyJournalScan.Scan(FState)));
  finally
    Journal.Free;
  end;
end;

procedure TJournalTests.ADirtyDocumentWritesOneJournalAfterTheDebounce;
var
  Journal: TTyJournal;
  Path: string;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    AssertEquals('a dirty document is pending', 1, Journal.PendingCount);
    Journal.Flush(GetTickCount64);
    AssertEquals('nothing is written before the debounce elapses', 0,
      Length(TTyJournalScan.Scan(FState)));
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
    AssertEquals('one journal is written after it', 1,
      Length(TTyJournalScan.Scan(FState)));
  finally
    Journal.Free;
  end;
end;

procedure TJournalTests.TheJournalCarriesTheDocumentPathAndItsUnsavedText;
var
  Entries: TTyJournalEntries;
  Journal: TTyJournal;
  Path: string;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
  finally
    Journal.Free;
  end;
  Entries := TTyJournalScan.Scan(FState);
  AssertEquals('exactly one journal was found', 1, Length(Entries));
  AssertEquals('it names the document', ExpandFileName(Path),
    Entries[0].DocumentPath);
  AssertEquals('it carries the unsaved text', UnicodeString(EditedText),
    Entries[0].Text);
  AssertTrue('it carries a snapshot time', Entries[0].SnapshotUnix > 0);
  AssertTrue('it names its own file', FileExists(Entries[0].JournalPath));
end;

procedure TJournalTests.ASecondFlushWithinTheDebounceWritesNothingNew;
var
  Journal: TTyJournal;
  Path, Written: string;
  Stamp: QWord;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Stamp := GetTickCount64;
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(Stamp + JournalDebounceMs + 1);
    AssertEquals('one journal exists', 1,
      Length(TTyJournalScan.Scan(FState)));
    Written := TTyJournalScan.Scan(FState)[0].JournalPath;
    Journal.Flush(Stamp + JournalDebounceMs + 2);
    AssertEquals('a flush with no new edit writes no second file', 1,
      Length(TTyJournalScan.Scan(FState)));
    AssertTrue('and the first file is still there', FileExists(Written));
  finally
    Journal.Free;
  end;
end;

procedure TJournalTests.DiscardingRemovesTheJournalFile;
var
  Journal: TTyJournal;
  Path: string;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
    AssertEquals('one journal exists', 1,
      Length(TTyJournalScan.Scan(FState)));
    Journal.Discard(FStore[0]);
    AssertEquals('discarding removes it', 0,
      Length(TTyJournalScan.Scan(FState)));
    AssertEquals('and it is no longer pending', 0, Journal.PendingCount);
  finally
    Journal.Free;
  end;
end;

procedure TJournalTests.TwoDirtyDocumentsGetTwoJournals;
var
  Journal: TTyJournal;
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.pas', FirstText);
  SecondPath := WriteSource('second.pas', SecondText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  FStore[1].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    Journal.NoteDocument(FStore[1]);
    AssertEquals('both are pending', 2, Journal.PendingCount);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
    AssertEquals('each document gets its own journal', 2,
      Length(TTyJournalScan.Scan(FState)));
  finally
    Journal.Free;
  end;
end;

procedure TJournalTests.ScanFindsAnOrphanedJournalAndReadsItsPath;
var
  Entries: TTyJournalEntries;
  Journal: TTyJournal;
  Path: string;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
  finally
    Journal.Free;
  end;
  FStore.Clear;
  Entries := TTyJournalScan.Scan(FState);
  AssertEquals('the journal outlives the document', 1, Length(Entries));
  AssertEquals('and still names it', ExpandFileName(Path),
    Entries[0].DocumentPath);
end;

procedure TJournalTests.ScanIgnoresADirectoryWithNoJournals;
begin
  AssertEquals('an absent directory yields nothing', 0,
    Length(TTyJournalScan.Scan(FState)));
  AssertTrue('create an empty state directory',
    ForceDirectories(IncludeTrailingPathDelimiter(FState) +
    JournalFolderName));
  AssertEquals('an empty directory yields nothing', 0,
    Length(TTyJournalScan.Scan(FState)));
end;

procedure TJournalTests.ScanSkipsAFileThatIsNotAJournal;
var
  Folder: string;
begin
  Folder := IncludeTrailingPathDelimiter(
    IncludeTrailingPathDelimiter(FState) + JournalFolderName);
  AssertTrue('create the journal folder', ForceDirectories(Folder));
  WriteTestFile(Folder + 'notes.txt', 'not a journal');
  WriteTestFile(Folder + 'truncated' + JournalFileExtension, 'schema=1');
  WriteTestFile(Folder + 'halfwritten' + JournalFileExtension,
    'schema=1'#13#10'path=C:\a\x.pas'#13#10'snapshot=1'#13#10'basesize=1'#13#10 +
    'basestamp=1'#13#10'text=zzzz'#13#10);
  AssertEquals('none of them is reported as a journal', 0,
    Length(TTyJournalScan.Scan(FState)));
end;

procedure TJournalTests.AJournalRoundTripsTextOutsideAscii;
var
  Entries: TTyJournalEntries;
  Journal: TTyJournal;
  Path: string;
  Wanted: UnicodeString;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  Wanted := UnicodeString('const S = ''') + WideChar($00E9) +
    WideChar($4E2D) + WideChar($041F) + UnicodeString(''';'#13#10);
  FStore[0].ReplaceText(Wanted);
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
  finally
    Journal.Free;
  end;
  Entries := TTyJournalScan.Scan(FState);
  AssertEquals('the journal was written', 1, Length(Entries));
  AssertTrue('text outside ascii survives the round trip',
    Entries[0].Text = Wanted);
end;

procedure TJournalTests.AnEmptiedDocumentStillWritesAJournal;
var
  Entries: TTyJournalEntries;
  Journal: TTyJournal;
  Path: string;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(''));
  AssertTrue('emptying the document marks it modified',
    FStore[0].Modified);
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    AssertEquals('an emptied document is pending', 1, Journal.PendingCount);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
  finally
    Journal.Free;
  end;
  Entries := TTyJournalScan.Scan(FState);
  AssertEquals('an emptied document is journalled like any other', 1,
    Length(Entries));
  AssertEquals('and its recorded text is empty', 0,
    Length(Entries[0].Text));
end;

procedure TJournalTests.TheJournalRecordsTheDiskBaselineItWasWrittenAgainst;
var
  Entries: TTyJournalEntries;
  Journal: TTyJournal;
  Path: string;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
  finally
    Journal.Free;
  end;
  Entries := TTyJournalScan.Scan(FState);
  AssertEquals('the journal was written', 1, Length(Entries));
  AssertEquals('it records the size the file had on disk',
    Int64(Length(FirstText)), Entries[0].BaseSizeBytes);
  AssertTrue('and the stamp the file had on disk',
    Entries[0].BaseStampUnix > 0);
end;


procedure TJournalTests.PollingWithNoNewEditRewritesNothing;
var
  I: Integer;
  Journal: TTyJournal;
  Path, Written: string;
  Stamp: QWord;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Stamp := GetTickCount64;
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(Stamp + JournalDebounceMs + 1);
    AssertEquals('the debounce writes one journal', 1,
      Length(TTyJournalScan.Scan(FState)));
    Written := TTyJournalScan.Scan(FState)[0].JournalPath;
    AssertTrue('remove it so any rewrite becomes visible',
      SysUtils.DeleteFile(Written));
    for I := 1 to 20 do
    begin
      Journal.NoteDocument(FStore[0]);
      Journal.Flush(Stamp + JournalDebounceMs + 1 + QWord(I));
    end;
    AssertEquals('a poll tick with no new edit rewrites nothing', 0,
      Length(TTyJournalScan.Scan(FState)));
  finally
    Journal.Free;
  end;
end;

procedure TJournalTests.AnEditAfterTheDebounceIsWrittenAgain;
var
  Journal: TTyJournal;
  Path, Written: string;
  Stamp: QWord;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  FStore[0].ReplaceText(UnicodeString(EditedText));
  Journal := TTyJournal.Create(FState);
  try
    Stamp := GetTickCount64;
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(Stamp + JournalDebounceMs + 1);
    Written := TTyJournalScan.Scan(FState)[0].JournalPath;
    AssertTrue('remove the first journal', SysUtils.DeleteFile(Written));
    FStore[0].ReplaceText(UnicodeString(EditedText) +
      UnicodeString('{ later }'#13#10));
    Journal.NoteDocument(FStore[0]);
    Journal.Flush(Stamp + 2 * JournalDebounceMs + 2);
    AssertEquals('a real edit past the debounce is written again', 1,
      Length(TTyJournalScan.Scan(FState)));
    AssertTrue('and it carries the later text',
      Pos(UnicodeString('{ later }'),
      TTyJournalScan.Scan(FState)[0].Text) > 0);
  finally
    Journal.Free;
  end;
end;


initialization
  RegisterTest(TJournalTests);

end.
