unit test_document;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document;

type
  TDocumentTests = class(TTestCase)
  private
    FTempDir: string;
    function TempPath(const AName: string): string;
    procedure AssertRawBytesEqual(const AMessage: string;
      const AExpected, AActual: RawByteString);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure LoadNoEditSavePreservesUtf8BomCrLfBytes;
    procedure EditPreservesDetectedCrLfAndBom;
    procedure ReplaceTextIncrementsVersionAndMarksModified;
    procedure SaveClearsModifiedWithoutResettingVersion;
    procedure UnsupportedBytesAreReadOnly;
    procedure SaveUsesAtomicSiblingReplacement;
    procedure LineEndingDetectionDistinguishesAllKinds;
    procedure EditedMixedLineEndingsCannotSave;
  end;

implementation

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

procedure RemoveTestTree(const APath: string);
var
  Search: TSearchRec;
  ChildPath: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(APath) + '*', faAnyFile, Search) = 0 then
  try
    repeat
      if (Search.Name = '.') or (Search.Name = '..') then
        Continue;
      ChildPath := IncludeTrailingPathDelimiter(APath) + Search.Name;
      if (Search.Attr and faDirectory) <> 0 then
        RemoveTestTree(ChildPath)
      else
      begin
        FileSetAttr(ChildPath, 0);
        DeleteFile(ChildPath);
      end;
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
  RemoveDir(APath);
end;

function TDocumentTests.TempPath(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FTempDir) + AName;
end;

procedure TDocumentTests.SetUp;
begin
  inherited SetUp;
  repeat
    FTempDir := IncludeTrailingPathDelimiter(GetTempDir(False)) +
      'tyfpcode-document-' + IntToStr(GetProcessID) + '-' +
      IntToStr(GetTickCount64) + '-' + IntToStr(Random(MaxInt));
  until not DirectoryExists(FTempDir);
  if not ForceDirectories(FTempDir) then
    Fail('Could not create test directory: ' + FTempDir);
end;

procedure TDocumentTests.TearDown;
begin
  if DirectoryExists(FTempDir) then
    RemoveTestTree(FTempDir);
  inherited TearDown;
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
  Failed: Boolean;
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
    {$IFDEF WINDOWS}
    LockedFile := TFileStream.Create(DestinationPath,
      fmOpenReadWrite or fmShareDenyWrite);
    try
      Failed := False;
      try Document.SaveAs(DestinationPath); except Failed := True; end;
    finally
      LockedFile.Free;
    end;
    AssertTrue('Locked atomic replacement must fail', Failed);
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

initialization
  RegisterTest(TDocumentTests);

end.
