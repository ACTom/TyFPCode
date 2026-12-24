unit test_document;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.core.encodings, test_support;

type
  TDocumentTests = class(TTestCase)
  private
    FTempDir: string;
    function TempPath(const AName: string): string;
    procedure AssertRawBytesEqual(const AMessage: string;
      const AExpected, AActual: RawByteString);
    procedure AssertNoSiblingTemporaryFiles(const ADirectory: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ExclusiveTemporaryCreationIsCollisionSafe;
    procedure LoadNoEditSavePreservesUtf8BomCrLfBytes;
    procedure EditPreservesDetectedCrLfAndBom;
    procedure ReplaceTextIncrementsVersionAndMarksModified;
    procedure SaveClearsModifiedWithoutResettingVersion;
    procedure UnsupportedBytesAreReadOnly;
    procedure RelativeLoadPathRemainsBoundAfterCurrentDirectoryChanges;
    procedure RelativeSaveAsPathRemainsBoundAfterCurrentDirectoryChanges;
    procedure StrictUtf8RejectsMalformedBoundarySequences;
    procedure StrictUtf8AcceptsAdjacentBoundarySequences;
    procedure SaveUsesAtomicSiblingReplacement;
    procedure LineEndingDetectionDistinguishesAllKinds;
    procedure EditedMixedLineEndingsCannotSave;
    procedure EditedCrLfTextSavesOneCrLfPerLine;
    procedure EditedTextKeepsTheDocumentsOwnLineEnding;
    procedure EditedMixedTextIsLeftExactlyAsGiven;
    procedure AFileNobodyElseTouchedIsNotReportedAsChanged;
    procedure SavingOverAnExternallyChangedFileIsRefused;
    procedure SaveOverwritingExternalChangesReplacesTheFile;
    procedure BaseBytesTracksTheJournaledDiskBaseline;
    procedure EditedCrTextSavesOneCrPerLine;
    procedure AnOverwritingSaveOfACleanDocumentWritesNothing;
  end;

implementation
type
  TConcurrentSaveThread = class(TThread)
  private
    FSourcePath: string;
    FDestinationPath: string;
    FErrorText: string;
  protected
    procedure Execute; override;
  public
    constructor Create(const ASourcePath, ADestinationPath: string);
    property ErrorText: string read FErrorText;
  end;

var
  ConcurrentReady: LongInt;
  ConcurrentStart: LongInt;

constructor TConcurrentSaveThread.Create(const ASourcePath,
  ADestinationPath: string);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FSourcePath := ASourcePath;
  FDestinationPath := ADestinationPath;
end;

procedure TConcurrentSaveThread.Execute;
var
  Document: TTyDocument;
begin
  Document := nil;
  try
    try
      Document := TTyDocument.Load(FSourcePath);
      Document.ReplaceText(UnicodeString('concurrent'#10));
    except
      on E: Exception do
        FErrorText := E.ClassName + ': ' + E.Message;
    end;

    InterlockedIncrement(ConcurrentReady);
    while InterlockedCompareExchange(ConcurrentStart, 0, 0) = 0 do
      Sleep(0);

    if (FErrorText = '') and Assigned(Document) then
    try
      Document.SaveAs(FDestinationPath);
    except
      on E: Exception do
        FErrorText := E.ClassName + ': ' + E.Message;
    end;
  finally
    Document.Free;
  end;
end;


function RawBytes(const ABytes: array of Byte): RawByteString;
var
  I: Integer;
begin
  Result := '';
  SetLength(Result, Length(ABytes));
  for I := 0 to High(ABytes) do
    Result[I + 1] := AnsiChar(ABytes[I]);
end;

procedure WriteRawBytes(const APath: string; const ABytes: RawByteString);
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

function ReadRawBytes(const APath: string): RawByteString;
var
  Stream: TFileStream;
begin
  Result := '';
  Stream := TFileStream.Create(APath, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Result, Stream.Size);
    if Length(Result) > 0 then
      Stream.ReadBuffer(Result[1], Length(Result));
  finally
    Stream.Free;
  end;
end;

procedure TDocumentTests.AssertRawBytesEqual(const AMessage: string;
  const AExpected, AActual: RawByteString);
var
  I: Integer;
begin
  AssertEquals(AMessage + ' length', Length(AExpected), Length(AActual));
  for I := 1 to Length(AExpected) do
    AssertEquals(AMessage + ' byte ' + IntToStr(I),
      Ord(AExpected[I]), Ord(AActual[I]));
end;

procedure TDocumentTests.AssertNoSiblingTemporaryFiles(
  const ADirectory: string);
var
  Search: TSearchRec;
  FoundName: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(ADirectory) +
    '*.tyfpcode-*.tmp', faAnyFile, Search) = 0 then
  begin
    FoundName := Search.Name;
    FindClose(Search);
    Fail('Unexpected sibling temporary remains: ' + FoundName);
  end;
end;

function TDocumentTests.TempPath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) + AName;
end;

procedure TDocumentTests.SetUp;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('tyfpcode-document-');
end;

procedure TDocumentTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  SetFallbackCodePage(0);
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the document test tree is removed: ' + FailedPath, Removed);
end;

procedure TDocumentTests.ExclusiveTemporaryCreationIsCollisionSafe;
const
  ThreadCount = 48;
var
  Threads: array of TConcurrentSaveThread;
  DestinationPaths: array of string;
  Document: TTyDocument;
  SourcePath, CollisionDestinationPath, CollisionPath: string;
  SourceBytes, DestinationBytes, CollisionBytes: RawByteString;
  CollisionExpected, ConcurrentExpected: RawByteString;
  Deadline: QWord;
  I: Integer;
begin
  SourcePath := TempPath('concurrent-source.txt');
  CollisionDestinationPath := TempPath('collision-destination.txt');
  CollisionPath := IncludeTrailingPathDelimiter(FTempDir) +
    '.collision-destination.txt.tyfpcode-' + IntToStr(GetProcessID) +
    '-1.tmp';
  SourceBytes := RawBytes([Ord('s'), Ord('o'), Ord('u'), Ord('r'), Ord('c'),
    Ord('e'), $0A]);
  DestinationBytes := RawBytes([Ord('i'), Ord('n'), Ord('i'), Ord('t'),
    Ord('i'), Ord('a'), Ord('l'), $0A]);
  CollisionBytes := RawBytes([Ord('r'), Ord('e'), Ord('s'), Ord('e'),
    Ord('r'), Ord('v'), Ord('e'), Ord('d'), $0A]);
  CollisionExpected := RawBytes([Ord('c'), Ord('o'), Ord('l'), Ord('l'),
    Ord('i'), Ord('s'), Ord('i'), Ord('o'), Ord('n'), $0A]);
  ConcurrentExpected := RawBytes([Ord('c'), Ord('o'), Ord('n'), Ord('c'),
    Ord('u'), Ord('r'), Ord('r'), Ord('e'), Ord('n'), Ord('t'), $0A]);
  WriteRawBytes(SourcePath, SourceBytes);
  WriteRawBytes(CollisionDestinationPath, DestinationBytes);
  AssertFalse('the collision fixture requires a fresh temporary serial: ' +
    CollisionPath, FileExists(CollisionPath));
  WriteRawBytes(CollisionPath, CollisionBytes);

  Document := TTyDocument.Load(SourcePath);
  try
    Document.ReplaceText(UnicodeString('collision'#10));
    Document.SaveAs(CollisionDestinationPath);
  finally
    Document.Free;
  end;
  AssertRawBytesEqual('Collision destination', CollisionExpected,
    ReadRawBytes(CollisionDestinationPath));
  AssertRawBytesEqual('Pre-existing collision candidate', CollisionBytes,
    ReadRawBytes(CollisionPath));
  AssertTrue(DeleteFile(CollisionPath));
  AssertNoSiblingTemporaryFiles(FTempDir);

  Threads := nil;
  DestinationPaths := nil;
  SetLength(Threads, ThreadCount);
  SetLength(DestinationPaths, ThreadCount);
  ConcurrentReady := 0;
  ConcurrentStart := 0;
  try
    for I := Low(Threads) to High(Threads) do
    begin
      DestinationPaths[I] := TempPath('concurrent-destination-' +
        IntToStr(I) + '.txt');
      Threads[I] := TConcurrentSaveThread.Create(SourcePath,
        DestinationPaths[I]);
      Threads[I].Start;
    end;

    Deadline := GetTickCount64 + 60000;
    while (InterlockedCompareExchange(ConcurrentReady, 0, 0) < ThreadCount) and
      (GetTickCount64 < Deadline) do
      Sleep(1);
    AssertEquals('All concurrent writers reached the start gate', ThreadCount,
      InterlockedCompareExchange(ConcurrentReady, 0, 0));

    InterlockedExchange(ConcurrentStart, 1);
    for I := Low(Threads) to High(Threads) do
      Threads[I].WaitFor;
    for I := Low(Threads) to High(Threads) do
      AssertEquals('Concurrent writer ' + IntToStr(I), '',
        Threads[I].ErrorText);
  finally
    InterlockedExchange(ConcurrentStart, 1);
    for I := Low(Threads) to High(Threads) do
      if Assigned(Threads[I]) then
      begin
        Threads[I].WaitFor;
        Threads[I].Free;
        Threads[I] := nil;
      end;
  end;

  for I := Low(DestinationPaths) to High(DestinationPaths) do
    AssertRawBytesEqual('Concurrent destination ' + IntToStr(I),
      ConcurrentExpected, ReadRawBytes(DestinationPaths[I]));
  AssertNoSiblingTemporaryFiles(FTempDir);
end;
procedure TDocumentTests.LoadNoEditSavePreservesUtf8BomCrLfBytes;
var
  Document: TTyDocument;
  LockedFile: TFileStream;
  Fixture: RawByteString;
  PathName: string;
begin
  PathName := TempPath('bom-crlf.txt');
  Fixture := RawBytes([$EF, $BB, $BF, Ord('a'), Ord('l'), Ord('p'), Ord('h'),
    Ord('a'), $0D, $0A, $C3, $A9, $0D, $0A]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    AssertEquals(Ord(teUtf8Bom), Ord(Document.Encoding));
    AssertEquals(Ord(tleCrLf), Ord(Document.LineEnding));
    AssertTrue(Document.Text = UnicodeString('alpha'#13#10) +
      WideChar($00E9) + #13#10);
    AssertFalse(Document.Modified);
    LockedFile := TFileStream.Create(PathName,
      fmOpenReadWrite or fmShareDenyWrite);
    try
      Document.Save;
    finally
      LockedFile.Free;
    end;
    AssertRawBytesEqual('No-edit save', Fixture, ReadRawBytes(PathName));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.EditPreservesDetectedCrLfAndBom;
var
  Document: TTyDocument;
  Fixture, Expected: RawByteString;
  PathName: string;
begin
  PathName := TempPath('edited.txt');
  Fixture := RawBytes([$EF, $BB, $BF, Ord('o'), Ord('l'), Ord('d'), $0D, $0A]);
  Expected := RawBytes([$EF, $BB, $BF, Ord('n'), Ord('e'), Ord('w'), $0D, $0A,
    $CE, $A9, $0D, $0A]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    Document.ReplaceText(UnicodeString('new'#10) + WideChar($03A9) + #10);
    Document.Save;
    AssertRawBytesEqual('Edited save', Expected, ReadRawBytes(PathName));
    AssertEquals(Ord(teUtf8Bom), Ord(Document.Encoding));
    AssertEquals(Ord(tleCrLf), Ord(Document.LineEnding));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.ReplaceTextIncrementsVersionAndMarksModified;
var
  Document: TTyDocument;
  PathName: string;
begin
  PathName := TempPath('version.txt');
  WriteRawBytes(PathName, RawBytes([Ord('a')]));
  Document := TTyDocument.Load(PathName);
  try
    AssertTrue(Document.Version = 0);
    Document.ReplaceText(UnicodeString('b'));
    AssertTrue(Document.Version = 1);
    AssertTrue(Document.Modified);
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.SaveClearsModifiedWithoutResettingVersion;
var
  Document: TTyDocument;
  PathName: string;
begin
  PathName := TempPath('saved-version.txt');
  WriteRawBytes(PathName, RawBytes([Ord('a'), $0A]));
  Document := TTyDocument.Load(PathName);
  try
    Document.ReplaceText(UnicodeString('b'#10));
    Document.Save;
    AssertFalse(Document.Modified);
    AssertTrue(Document.Version = 1);
    AssertRawBytesEqual('Saved content', RawBytes([Ord('b'), $0A]),
      ReadRawBytes(PathName));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.UnsupportedBytesAreReadOnly;
var
  Document: TTyDocument;
  Fixture: RawByteString;
  PathName, SaveAsPath: string;
  Failed: Boolean;
begin
  PathName := TempPath('unsupported.bin');
  SaveAsPath := TempPath('unsupported-copy.txt');
  Fixture := RawBytes([$81, $8D, $8F]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    AssertEquals(Ord(teUnsupported), Ord(Document.Encoding));
    AssertFalse(Document.CanSave);
    Failed := False;
    try Document.ReplaceText(UnicodeString('replacement')); except Failed := True; end;
    AssertTrue('Unsupported text must reject edits', Failed);
    Failed := False;
    try Document.Save; except Failed := True; end;
    AssertTrue('Unsupported text must reject Save', Failed);
    Failed := False;
    try Document.SaveAs(SaveAsPath); except Failed := True; end;
    AssertTrue('Unsupported text must reject SaveAs', Failed);
    AssertFalse('SaveAs destination must not be created', FileExists(SaveAsPath));
    AssertRawBytesEqual('Unsupported source', Fixture, ReadRawBytes(PathName));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.SaveUsesAtomicSiblingReplacement;
var
  Document: TTyDocument;
  LockedFile: TFileStream;
  SourceBytes, DestinationBytes, Expected: RawByteString;
  SourcePath, DestinationPath: string;
  {$IFDEF WINDOWS}
  ReplacementErrorCode: LongInt;
  {$ENDIF}
begin
  SourcePath := TempPath('atomic-source.txt');
  DestinationPath := TempPath('atomic-destination.txt');
  SourceBytes := RawBytes([Ord('o'), Ord('l'), Ord('d'), $0A]);
  DestinationBytes := RawBytes([Ord('k'), Ord('e'), Ord('e'), Ord('p'), $0A]);
  Expected := RawBytes([Ord('n'), Ord('e'), Ord('w'), $0A]);
  WriteRawBytes(SourcePath, SourceBytes);
  WriteRawBytes(DestinationPath, DestinationBytes);
  Document := TTyDocument.Load(SourcePath);
  try
    Document.ReplaceText(UnicodeString('new'#10));
    AssertNoSiblingTemporaryFiles(ExtractFileDir(DestinationPath));
    {$IFDEF WINDOWS}
    LockedFile := TFileStream.Create(DestinationPath,
      fmOpenReadWrite or fmShareDenyWrite);
    try
      try
        Document.SaveAs(DestinationPath);
        Fail('Locked destination replacement unexpectedly succeeded');
      except
        on E: EOSError do
        begin
          ReplacementErrorCode := E.ErrorCode;
          AssertTrue('Replacement must fail with sharing/access error, got ' +
            IntToStr(ReplacementErrorCode), (ReplacementErrorCode = 5) or
            (ReplacementErrorCode = 32));
        end;
      end;
    finally
      LockedFile.Free;
    end;
    AssertNoSiblingTemporaryFiles(ExtractFileDir(DestinationPath));
    AssertRawBytesEqual('Failed replacement destination', DestinationBytes,
      ReadRawBytes(DestinationPath));
    AssertRawBytesEqual('Failed replacement source', SourceBytes,
      ReadRawBytes(SourcePath));
    AssertEquals(SourcePath, Document.Path);
    AssertTrue(Document.Modified);
    AssertTrue(Document.Version = 1);
    {$ENDIF}
    Document.SaveAs(DestinationPath);
    AssertRawBytesEqual('Successful atomic replacement', Expected,
      ReadRawBytes(DestinationPath));
    AssertRawBytesEqual('SaveAs leaves source intact', SourceBytes,
      ReadRawBytes(SourcePath));
    AssertEquals(DestinationPath, Document.Path);
    AssertFalse(Document.Modified);
    AssertNoSiblingTemporaryFiles(ExtractFileDir(DestinationPath));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.LineEndingDetectionDistinguishesAllKinds;
const
  Names: array[0..4] of string = ('lf.txt', 'crlf.txt', 'cr.txt',
    'mixed.txt', 'none.txt');
  Expected: array[0..4] of TTyLineEnding = (tleLf, tleCrLf, tleCr,
    tleMixed, tleNone);
var
  Fixtures: array[0..4] of RawByteString;
  Document: TTyDocument;
  I: Integer;
  PathName: string;
begin
  Fixtures[0] := RawBytes([Ord('a'), $0A, Ord('b')]);
  Fixtures[1] := RawBytes([Ord('a'), $0D, $0A, Ord('b')]);
  Fixtures[2] := RawBytes([Ord('a'), $0D, Ord('b')]);
  Fixtures[3] := RawBytes([Ord('a'), $0D, $0A, Ord('b'), $0A, Ord('c')]);
  Fixtures[4] := RawBytes([Ord('a')]);
  for I := Low(Fixtures) to High(Fixtures) do
  begin
    PathName := TempPath(Names[I]);
    WriteRawBytes(PathName, Fixtures[I]);
    Document := TTyDocument.Load(PathName);
    try
      AssertEquals(Names[I], Ord(Expected[I]), Ord(Document.LineEnding));
    finally
      Document.Free;
    end;
  end;
end;

procedure TDocumentTests.EditedMixedLineEndingsCannotSave;
var
  Document: TTyDocument;
  Fixture: RawByteString;
  PathName: string;
  Failed: Boolean;
begin
  PathName := TempPath('mixed-read-only-after-edit.txt');
  Fixture := RawBytes([Ord('a'), $0D, $0A, Ord('b'), $0A]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    AssertEquals(Ord(tleMixed), Ord(Document.LineEnding));
    AssertTrue(Document.CanSave);
    Document.ReplaceText(UnicodeString('changed'#10));
    AssertFalse(Document.CanSave);
    Failed := False;
    try Document.Save; except Failed := True; end;
    AssertTrue('Edited mixed line endings must reject Save', Failed);
    AssertRawBytesEqual('Mixed source', Fixture, ReadRawBytes(PathName));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.EditedCrLfTextSavesOneCrLfPerLine;
var
  Document: TTyDocument;
  Fixture, Expected: RawByteString;
  PathName: string;
begin
  PathName := TempPath('edited-crlf.txt');
  Fixture := RawBytes([Ord('a'), $0D, $0A, Ord('b'), $0D, $0A]);
  Expected := RawBytes([Ord('x'), $0D, $0A, Ord('y'), $0D, $0A]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    AssertEquals(Ord(tleCrLf), Ord(Document.LineEnding));
    Document.ReplaceText(UnicodeString('x'#13#10'y'#13#10));
    Document.Save;
    AssertRawBytesEqual('Edited CRLF text keeps one CRLF per line', Expected,
      ReadRawBytes(PathName));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.EditedTextKeepsTheDocumentsOwnLineEnding;
var
  Document: TTyDocument;
  Fixture: RawByteString;
  PathName: string;
begin
  PathName := TempPath('edited-text-ending.txt');
  Fixture := RawBytes([Ord('a'), $0D, $0A, Ord('b'), $0D, $0A]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    AssertEquals(Ord(tleCrLf), Ord(Document.LineEnding));
    Document.ReplaceText(UnicodeString('x'#10'y'#10));
    AssertEquals('the text a reader gets back carries the document ending',
      UnicodeString('x'#13#10'y'#13#10), Document.Text);
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.EditedMixedTextIsLeftExactlyAsGiven;
var
  Document: TTyDocument;
  Fixture: RawByteString;
  PathName: string;
begin
  PathName := TempPath('edited-mixed-ending.txt');
  Fixture := RawBytes([Ord('a'), $0D, $0A, Ord('b'), $0A]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    AssertEquals(Ord(tleMixed), Ord(Document.LineEnding));
    Document.ReplaceText(UnicodeString('x'#13#10'y'#10));
    AssertEquals('a mixed document has no one ending to impose',
      UnicodeString('x'#13#10'y'#10), Document.Text);
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.EditedCrTextSavesOneCrPerLine;
var
  Document: TTyDocument;
  Fixture, Expected: RawByteString;
  PathName: string;
begin
  PathName := TempPath('edited-cr.txt');
  Fixture := RawBytes([Ord('a'), $0D, Ord('b'), $0D]);
  Expected := RawBytes([Ord('x'), $0D, Ord('y'), $0D]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    AssertEquals(Ord(tleCr), Ord(Document.LineEnding));
    Document.ReplaceText(UnicodeString('x'#13#10'y'#13#10));
    Document.Save;
    AssertRawBytesEqual('Edited CR document keeps one CR per line', Expected,
      ReadRawBytes(PathName));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.RelativeLoadPathRemainsBoundAfterCurrentDirectoryChanges;
var
  Document: TTyDocument;
  OriginalDirectory, SourceDirectory, DriftDirectory: string;
  RelativeName, SourcePath, DriftPath, ExpectedPath: string;
  SourceBytes, DriftBytes, ExpectedBytes: RawByteString;
begin
  SourceDirectory := TempPath('relative-load-source');
  DriftDirectory := TempPath('relative-load-drift');
  AssertTrue(ForceDirectories(SourceDirectory));
  AssertTrue(ForceDirectories(DriftDirectory));
  RelativeName := 'document.txt';
  SourcePath := IncludeTrailingPathDelimiter(SourceDirectory) + RelativeName;
  DriftPath := IncludeTrailingPathDelimiter(DriftDirectory) + RelativeName;
  SourceBytes := RawBytes([Ord('s'), Ord('o'), Ord('u'), Ord('r'), Ord('c'),
    Ord('e'), $0A]);
  DriftBytes := RawBytes([Ord('d'), Ord('r'), Ord('i'), Ord('f'), Ord('t'),
    $0A]);
  ExpectedBytes := RawBytes([Ord('s'), Ord('a'), Ord('v'), Ord('e'), Ord('d'),
    $0A]);
  WriteRawBytes(SourcePath, SourceBytes);
  WriteRawBytes(DriftPath, DriftBytes);

  OriginalDirectory := GetCurrentDir;
  Document := nil;
  try
    AssertTrue(SetCurrentDir(SourceDirectory));
    ExpectedPath := ExpandFileName(RelativeName);
    Document := TTyDocument.Load(RelativeName);
    Document.ReplaceText(UnicodeString('saved'#10));
    AssertTrue(SetCurrentDir(DriftDirectory));
    Document.Save;
    AssertRawBytesEqual('Relative Load source', ExpectedBytes,
      ReadRawBytes(SourcePath));
    AssertRawBytesEqual('Relative Load drift target', DriftBytes,
      ReadRawBytes(DriftPath));
    AssertEquals(ExpectedPath, Document.Path);
  finally
    Document.Free;
    AssertTrue(SetCurrentDir(OriginalDirectory));
  end;
end;

procedure TDocumentTests.RelativeSaveAsPathRemainsBoundAfterCurrentDirectoryChanges;
var
  Document: TTyDocument;
  OriginalDirectory, SaveDirectory, DriftDirectory: string;
  RelativeName, SourcePath, SavePath, DriftPath, ExpectedPath: string;
  SourceBytes, DriftBytes, FirstBytes, SecondBytes: RawByteString;
begin
  SaveDirectory := TempPath('relative-saveas-target');
  DriftDirectory := TempPath('relative-saveas-drift');
  AssertTrue(ForceDirectories(SaveDirectory));
  AssertTrue(ForceDirectories(DriftDirectory));
  RelativeName := 'saved-as.txt';
  SourcePath := TempPath('relative-saveas-source.txt');
  SavePath := IncludeTrailingPathDelimiter(SaveDirectory) + RelativeName;
  DriftPath := IncludeTrailingPathDelimiter(DriftDirectory) + RelativeName;
  SourceBytes := RawBytes([Ord('o'), Ord('l'), Ord('d'), $0A]);
  DriftBytes := RawBytes([Ord('k'), Ord('e'), Ord('e'), Ord('p'), $0A]);
  FirstBytes := RawBytes([Ord('f'), Ord('i'), Ord('r'), Ord('s'), Ord('t'),
    $0A]);
  SecondBytes := RawBytes([Ord('s'), Ord('e'), Ord('c'), Ord('o'), Ord('n'),
    Ord('d'), $0A]);
  WriteRawBytes(SourcePath, SourceBytes);
  WriteRawBytes(DriftPath, DriftBytes);

  OriginalDirectory := GetCurrentDir;
  Document := TTyDocument.Load(SourcePath);
  try
    AssertTrue(SetCurrentDir(SaveDirectory));
    ExpectedPath := ExpandFileName(RelativeName);
    Document.ReplaceText(UnicodeString('first'#10));
    Document.SaveAs(RelativeName);
    AssertRawBytesEqual('Initial relative SaveAs', FirstBytes,
      ReadRawBytes(SavePath));

    AssertTrue(SetCurrentDir(DriftDirectory));
    Document.ReplaceText(UnicodeString('second'#10));
    Document.Save;
    AssertRawBytesEqual('Relative SaveAs bound target', SecondBytes,
      ReadRawBytes(SavePath));
    AssertRawBytesEqual('Relative SaveAs drift target', DriftBytes,
      ReadRawBytes(DriftPath));
    AssertEquals(ExpectedPath, Document.Path);
  finally
    Document.Free;
    AssertTrue(SetCurrentDir(OriginalDirectory));
  end;
end;

procedure TDocumentTests.StrictUtf8RejectsMalformedBoundarySequences;
const
  Names: array[0..6] of string = ('overlong-2', 'overlong-3', 'surrogate',
    'above-max', 'invalid-lead', 'truncated-3', 'truncated-4');
  FixtureCount = 7;
var
  Document: TTyDocument;
  Fixture: RawByteString;
  PathName: string;
  Failed: Boolean;
  I: Integer;

  function FixtureFor(const AIndex: Integer): RawByteString;
  begin
    case AIndex of
      0: Result := RawBytes([$C0, $80]);
      1: Result := RawBytes([$E0, $80, $80]);
      2: Result := RawBytes([$ED, $A0, $80]);
      3: Result := RawBytes([$F4, $90, $80, $80]);
      4: Result := RawBytes([$F5, $80, $80, $80]);
      5: Result := RawBytes([$E2, $82]);
      6: Result := RawBytes([$F0, $90, $80]);
    else
      Result := '';
    end;
  end;

begin
  SetFallbackCodePage(CodePageAscii);
  for I := 0 to FixtureCount - 1 do
  begin
    Fixture := FixtureFor(I);
    PathName := TempPath('strict-invalid-' + Names[I] + '.bin');
    WriteRawBytes(PathName, Fixture);
    Document := TTyDocument.Load(PathName);
    try
      AssertEquals(Names[I], Ord(teUnsupported), Ord(Document.Encoding));
      AssertFalse(Names[I] + ' CanSave', Document.CanSave);
      AssertTrue(Names[I] + ' version', Document.Version = 0);
      AssertFalse(Names[I] + ' modified before rejection', Document.Modified);

      Failed := False;
      try
        Document.ReplaceText(UnicodeString('replacement'));
      except
        Failed := True;
      end;
      AssertTrue(Names[I] + ' edit rejection', Failed);
      AssertTrue(Names[I] + ' version after rejection', Document.Version = 0);
      AssertFalse(Names[I] + ' modified after rejection', Document.Modified);

      Failed := False;
      try
        Document.Save;
      except
        Failed := True;
      end;
      AssertTrue(Names[I] + ' save rejection', Failed);
      AssertRawBytesEqual(Names[I] + ' raw bytes', Fixture,
        ReadRawBytes(PathName));
    finally
      Document.Free;
    end;
  end;
end;

procedure TDocumentTests.StrictUtf8AcceptsAdjacentBoundarySequences;
const
  Names: array[0..6] of string = ('min-2', 'max-2', 'min-3', 'pre-surrogate',
    'post-surrogate', 'min-4', 'max-4');
  FixtureCount = 7;
var
  Document: TTyDocument;
  Fixture: RawByteString;
  PathName: string;
  I: Integer;

  function FixtureFor(const AIndex: Integer): RawByteString;
  begin
    case AIndex of
      0: Result := RawBytes([$C2, $80]);
      1: Result := RawBytes([$DF, $BF]);
      2: Result := RawBytes([$E0, $A0, $80]);
      3: Result := RawBytes([$ED, $9F, $BF]);
      4: Result := RawBytes([$EE, $80, $80]);
      5: Result := RawBytes([$F0, $90, $80, $80]);
      6: Result := RawBytes([$F4, $8F, $BF, $BF]);
    else
      Result := '';
    end;
  end;

begin
  for I := 0 to FixtureCount - 1 do
  begin
    Fixture := FixtureFor(I);
    PathName := TempPath('strict-valid-' + Names[I] + '.txt');
    WriteRawBytes(PathName, Fixture);
    Document := TTyDocument.Load(PathName);
    try
      AssertEquals(Names[I], Ord(teUtf8), Ord(Document.Encoding));
      AssertTrue(Names[I] + ' CanSave', Document.CanSave);
      AssertFalse(Names[I] + ' Modified', Document.Modified);
      Document.Save;
      AssertRawBytesEqual(Names[I] + ' raw bytes', Fixture,
        ReadRawBytes(PathName));
    finally
      Document.Free;
    end;
  end;
end;

procedure TDocumentTests.AFileNobodyElseTouchedIsNotReportedAsChanged;
var
  Document: TTyDocument;
  PathName: string;
begin
  PathName := TempPath('untouched.txt');
  WriteRawBytes(PathName, RawBytes([Ord('a'), $0D, $0A]));
  Document := TTyDocument.Load(PathName);
  try
    AssertFalse('A freshly loaded file has not changed underneath us',
      Document.ExternallyChanged);
    Document.ReplaceText(UnicodeString('b'#13#10));
    AssertFalse('Editing in the Workbench is not an external change',
      Document.ExternallyChanged);
    Document.Save;
    AssertFalse('Our own Save is not an external change',
      Document.ExternallyChanged);
    Document.ReplaceText(UnicodeString('c'#13#10));
    Document.Save;
    AssertRawBytesEqual('A second Save still writes',
      RawBytes([Ord('c'), $0D, $0A]), ReadRawBytes(PathName));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.SavingOverAnExternallyChangedFileIsRefused;
var
  Document: TTyDocument;
  Intruder: RawByteString;
  PathName: string;
  Failed: Boolean;
begin
  PathName := TempPath('external-change.txt');
  WriteRawBytes(PathName, RawBytes([Ord('a'), $0D, $0A]));
  Intruder := RawBytes([Ord('x'), Ord('y'), $0D, $0A]);
  Document := TTyDocument.Load(PathName);
  try
    Document.ReplaceText(UnicodeString('workbench'#13#10));
    WriteRawBytes(PathName, Intruder);
    AssertTrue('A write by someone else is an external change',
      Document.ExternallyChanged);
    Failed := False;
    try Document.Save; except Failed := True; end;
    AssertTrue('Save must refuse rather than overwrite it', Failed);
    AssertRawBytesEqual('The other write must survive', Intruder,
      ReadRawBytes(PathName));
    AssertTrue('And the edit is still in hand', Document.Modified);
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.SaveOverwritingExternalChangesReplacesTheFile;
var
  Document: TTyDocument;
  PathName: string;
begin
  PathName := TempPath('external-overwrite.txt');
  WriteRawBytes(PathName, RawBytes([Ord('a'), $0D, $0A]));
  Document := TTyDocument.Load(PathName);
  try
    Document.ReplaceText(UnicodeString('workbench'#13#10));
    WriteRawBytes(PathName, RawBytes([Ord('x'), $0D, $0A]));
    Document.SaveOverwritingExternalChanges;
    AssertRawBytesEqual('An explicit overwrite writes the Document',
      RawBytes([Ord('w'), Ord('o'), Ord('r'), Ord('k'), Ord('b'), Ord('e'),
        Ord('n'), Ord('c'), Ord('h'), $0D, $0A]), ReadRawBytes(PathName));
    AssertFalse('And the file is no longer changed underneath us',
      Document.ExternallyChanged);
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.BaseBytesTracksTheJournaledDiskBaseline;
var
  Document: TTyDocument;
  Fixture, Overwritten: RawByteString;
  PathName: string;
begin
  PathName := TempPath('base-bytes.txt');
  Fixture := RawBytes([Ord('a'), $0D, $0A]);
  Overwritten := RawBytes([Ord('w'), Ord('o'), Ord('r'), Ord('k'),
    Ord('b'), Ord('e'), Ord('n'), Ord('c'), Ord('h'), $0D, $0A]);
  WriteRawBytes(PathName, Fixture);
  Document := TTyDocument.Load(PathName);
  try
    AssertRawBytesEqual('Load captures the disk baseline', Fixture,
      Document.BaseBytes);
    Document.ReplaceText(UnicodeString('workbench'#13#10));
    AssertRawBytesEqual('ReplaceText leaves the baseline untouched',
      Fixture, Document.BaseBytes);
    WriteRawBytes(PathName, RawBytes([Ord('x'), $0D, $0A]));
    Document.SaveOverwritingExternalChanges;
    AssertRawBytesEqual('Overwrite rebaselines to the new disk bytes',
      Overwritten, Document.BaseBytes);
    AssertRawBytesEqual('Overwrite writes the document', Overwritten,
      ReadRawBytes(PathName));
  finally
    Document.Free;
  end;
end;

procedure TDocumentTests.AnOverwritingSaveOfACleanDocumentWritesNothing;
var
  Document: TTyDocument;
  PathName: string;
begin
  PathName := TempPath('clean-missing.txt');
  WriteRawBytes(PathName, RawBytes([Ord('a'), $0D, $0A]));
  Document := TTyDocument.Load(PathName);
  try
    AssertTrue('the file is removed behind the Document',
      SysUtils.DeleteFile(PathName));
    Document.SaveOverwritingExternalChanges;
    AssertFalse('an unmodified Document writes nothing', FileExists(PathName));
  finally
    Document.Free;
  end;
end;

initialization
  RegisterTest(TDocumentTests);

end.
