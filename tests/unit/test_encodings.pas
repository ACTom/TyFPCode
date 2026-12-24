unit test_encodings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.encodings,
  tyfpcode.core.document, test_support;

type
  TEncodingsTests = class(TTestCase)
  private
    FFolder: string;
    function FileOf(const ABytes: RawByteString): string;
    procedure CheckRound(const AName: string; const ACoding: TTyTextCoding;
      const AText: UnicodeString; const ABytes: RawByteString);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EveryEncodingGoesBothWays;
    procedure DetectionTakesTheMarkThenUtf8ThenTheCodePage;
    procedure BytesThatNoEncodingExplainsStayUnread;
    procedure ACharacterTheEncodingLacksIsFound;
    procedure CodingsAreNamedAndComeBackFromTheirNames;
    procedure TheOfferNamesEachCodingOnce;
    procedure AGbkFileOpensAndSavesInGbk;
    procedure AUtf16FileSavesWithItsMark;
    procedure ALostCharacterRefusesTheSaveAndNamesItsLine;
    procedure ReadingAnotherWayShowsTheSameBytes;
    procedure WritingAnotherWayChangesOnlyTheBytes;
    procedure AReloadKeepsTheChosenEncoding;
    procedure AChosenUtf16IsDroppedForAFileThatIsNone;
    procedure ACodePageChosenOverUtf8StaysChosen;
    procedure AFileWithZeroBytesIsBinary;
    procedure AChosenLineEndingIsWritten;
    procedure MixedLineEndingsCanBeSettled;
  end;

implementation

const
  GbkChinese: RawByteString = #$D6#$D0#$CE#$C4;

procedure TEncodingsTests.SetUp;
begin
  FFolder := CreateTestDirectory('encodings');
  SetFallbackCodePage(CodePageGbk);
end;

procedure TEncodingsTests.TearDown;
var
  Reason: string;
begin
  SetFallbackCodePage(0);
  AssertTrue('the test tree is removed: ' + Reason,
    RemoveTestTree(FFolder, GetTickCount64 + 5000, Reason));
end;

function TEncodingsTests.FileOf(const ABytes: RawByteString): string;
begin
  Result := IncludeTrailingPathDelimiter(FFolder) + 'unit1.pas';
  WriteTestFile(Result, ABytes);
end;

function Same(const ALeft, ARight: RawByteString): Boolean;
begin
  Result := (Length(ALeft) = Length(ARight)) and ((ALeft = '') or
    (CompareByte(ALeft[1], ARight[1], Length(ALeft)) = 0));
end;

procedure TEncodingsTests.CheckRound(const AName: string;
  const ACoding: TTyTextCoding; const AText: UnicodeString;
  const ABytes: RawByteString);
var
  Bytes: RawByteString;
  LostAt: Integer;
  Text: UnicodeString;
begin
  AssertTrue(AName + ' can be written',
    TryEncodeText(AText, ACoding, Bytes, LostAt));
  AssertTrue(AName + ' writes its bytes', Same(Bytes, ABytes));
  AssertTrue(AName + ' can be read', TryDecodeText(ABytes, ACoding, Text));
  AssertTrue(AName + ' reads its text', Text = AText);
end;

procedure TEncodingsTests.EveryEncodingGoesBothWays;
const
  Chinese: UnicodeString = #$4E2D#$6587;
begin
  CheckRound('UTF-8', TextCoding(teUtf8), 'a' + Chinese,
    'a'#$E4#$B8#$AD#$E6#$96#$87);
  CheckRound('UTF-8 with a mark', TextCoding(teUtf8Bom), 'a',
    #$EF#$BB#$BF'a');
  CheckRound('UTF-16 little endian', TextCoding(teUtf16Le), 'a' + Chinese,
    #$FF#$FE'a'#0#$2D#$4E#$87#$65);
  CheckRound('UTF-16 big endian', TextCoding(teUtf16Be), 'a' + Chinese,
    #$FE#$FF#0'a'#$4E#$2D#$65#$87);
  CheckRound('GBK', TextCoding(teCodePage, CodePageGbk), 'a' + Chinese,
    'a' + GbkChinese);
  CheckRound('GB18030', TextCoding(teCodePage, CodePageGb18030), Chinese,
    GbkChinese);
  CheckRound('Big5', TextCoding(teCodePage, 950), Chinese,
    #$A4#$A4#$A4#$E5);
  CheckRound('Windows-1252', TextCoding(teCodePage, 1252),
    'caf'#$00E9, 'caf'#$E9);
  CheckRound('an empty file', TextCoding(teCodePage, CodePageGbk), '', '');
end;

procedure TEncodingsTests.DetectionTakesTheMarkThenUtf8ThenTheCodePage;

  procedure Check(const AName: string; const ABytes: RawByteString;
    const AExpected: TTyTextCoding);
  begin
    AssertEquals(AName, CodingId(AExpected),
      CodingId(DetectCoding(ABytes, CodePageGbk)));
  end;

begin
  Check('nothing', '', TextCoding(teUtf8));
  Check('letters', 'unit a;', TextCoding(teUtf8));
  Check('a mark', #$EF#$BB#$BF'unit', TextCoding(teUtf8Bom));
  Check('a UTF-16 mark', #$FF#$FE'a'#0, TextCoding(teUtf16Le));
  Check('a big endian mark', #$FE#$FF#0'a', TextCoding(teUtf16Be));
  Check('UTF-8 letters', #$E4#$B8#$AD, TextCoding(teUtf8));
  Check('GBK letters', GbkChinese, TextCoding(teCodePage, CodePageGbk));
end;

procedure TEncodingsTests.BytesThatNoEncodingExplainsStayUnread;

  procedure Check(const AName: string; const ABytes: RawByteString);
  begin
    AssertEquals(AName, Ord(teUnsupported),
      Ord(DetectCoding(ABytes, CodePageGbk).Encoding));
  end;

begin
  Check('half a character', #$D6);
  Check('a program', 'MZ'#$90#0#3#0#$FF#$FF);
  Check('half a UTF-16 unit', #$FF#$FE'a');
end;

procedure TEncodingsTests.ACharacterTheEncodingLacksIsFound;
var
  Bytes: RawByteString;
  LostAt: Integer;
begin
  AssertFalse('Greek is not in Windows-1252',
    TryEncodeText('ab'#$03B1'c', TextCoding(teCodePage, 1252), Bytes,
    LostAt));
  AssertEquals('the place of the letter', 3, LostAt);
  AssertTrue('no bytes are given', Bytes = '');
end;

procedure TEncodingsTests.CodingsAreNamedAndComeBackFromTheirNames;
var
  Back, Coding: TTyTextCoding;
begin
  AssertEquals('GBK', CodingTitle(TextCoding(teCodePage, CodePageGbk)));
  AssertEquals('UTF-16 LE', CodingTitle(TextCoding(teUtf16Le)));
  AssertEquals('Code page 437', CodingTitle(TextCoding(teCodePage, 437)));
  for Coding in OfferedCodings do
  begin
    AssertTrue(CodingTitle(Coding) + ' comes back',
      TryCodingFromId(CodingId(Coding), Back));
    AssertTrue(CodingTitle(Coding) + ' is the same', Back = Coding);
  end;
  AssertFalse('no coding', TryCodingFromId('cp', Back));
  AssertFalse('no number', TryCodingFromId('cpx', Back));
end;

procedure TEncodingsTests.TheOfferNamesEachCodingOnce;
var
  Coding: TTyTextCoding;
  Seen: TStringList;
begin
  Seen := TStringList.Create;
  try
    for Coding in OfferedCodings do
    begin
      AssertEquals(CodingTitle(Coding) + ' is offered once', -1,
        Seen.IndexOf(CodingId(Coding)));
      Seen.Add(CodingId(Coding));
    end;
    AssertTrue('GBK is offered', Seen.IndexOf('cp936') >= 0);
    AssertEquals('UTF-8 is first', 0, Seen.IndexOf('utf-8'));
  finally
    Seen.Free;
  end;
end;

procedure TEncodingsTests.AGbkFileOpensAndSavesInGbk;
var
  Document: TTyDocument;
  Path: string;
begin
  Path := FileOf('// '#$D6#$D0#$CE#$C4#13#10'unit a;'#13#10);
  Document := TTyDocument.Load(Path);
  try
    AssertTrue('the Chinese text is shown',
      Document.Text = '// '#$4E2D#$6587#13#10'unit a;'#13#10);
    AssertTrue('it can be saved', Document.CanSave);
    Document.ReplaceText('// '#$6587#13#10'unit a;'#13#10);
    Document.Save;
    AssertTrue('it is written in GBK',
      Same(ReadTestFile(Path),
      '// '#$CE#$C4#13#10'unit a;'#13#10));
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.AUtf16FileSavesWithItsMark;
var
  Document: TTyDocument;
  Path: string;
begin
  Path := FileOf(#$FF#$FE'a'#0#10#0);
  Document := TTyDocument.Load(Path);
  try
    AssertTrue('the text is shown', Document.Text = 'a'#10);
    Document.ReplaceText('b'#10);
    Document.Save;
    AssertTrue('the mark stays', Same(ReadTestFile(Path),
      #$FF#$FE'b'#0#10#0));
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.ALostCharacterRefusesTheSaveAndNamesItsLine;
var
  Document: TTyDocument;
  Path, Reason: string;
begin
  Path := FileOf('caf'#$E9);
  SetFallbackCodePage(1252);
  Document := TTyDocument.Load(Path);
  try
    Document.ReplaceText('caf'#$00E9#10'x'#$4E2D);
    Reason := '';
    try
      Document.Save;
    except
      on E: Exception do
        Reason := E.Message;
    end;
    AssertEquals('the reason', 'Windows-1252 has no character for "' +
      UTF8Encode(UnicodeString(#$4E2D)) + '" in line 2. Save the file ' +
      'with another encoding.', Reason);
    AssertTrue('the file is as it was', Same(ReadTestFile(Path),
      'caf'#$E9));
    AssertTrue('the edit is kept', Document.Modified);
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.ReadingAnotherWayShowsTheSameBytes;
var
  Document: TTyDocument;
  Path, Reason: string;
begin
  Path := FileOf(#$A4#$A4#$A4#$E5);
  Document := TTyDocument.Load(Path);
  try
    AssertTrue('GBK reads other letters', Document.Text <> #$4E2D#$6587);
    AssertTrue('Big5 can read it',
      Document.ReadAs(TextCoding(teCodePage, 950), Reason));
    AssertTrue('Big5 reads the letters', Document.Text = #$4E2D#$6587);
    AssertFalse('nothing was changed', Document.Modified);
    AssertFalse('UTF-8 cannot read it',
      Document.ReadAs(TextCoding(teUtf8), Reason));
    AssertEquals('the reason', 'The file is not UTF-8.', Reason);
    AssertTrue('the text stays', Document.Text = #$4E2D#$6587);
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.WritingAnotherWayChangesOnlyTheBytes;
var
  Document: TTyDocument;
  Path: string;
begin
  Path := FileOf(GbkChinese);
  Document := TTyDocument.Load(Path);
  try
    Document.WriteAs(TextCoding(teUtf8Bom));
    AssertTrue('there is something to save', Document.Modified);
    Document.Save;
    AssertTrue('the bytes are UTF-8 with a mark', Same(ReadTestFile(Path),
      #$EF#$BB#$BF#$E4#$B8#$AD#$E6#$96#$87));
    AssertTrue('the text is the same', Document.Text = #$4E2D#$6587);
    AssertFalse('it is saved', Document.Modified);
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.AReloadKeepsTheChosenEncoding;
var
  Document: TTyDocument;
  Path, Reason: string;
begin
  Path := FileOf(#$A4#$A4);
  Document := TTyDocument.Load(Path);
  try
    AssertTrue('it is read as Big5',
      Document.ReadAs(TextCoding(teCodePage, 950), Reason));
    WriteTestFile(Path, #$A4#$E5);
    Document.Reload;
    AssertTrue('the new letter is read as Big5', Document.Text = #$6587);
    WriteTestFile(Path, #$E4#$B8#$AD);
    Document.Reload;
    AssertTrue('a file that became UTF-8 is read as such',
      Document.Text = #$4E2D);
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.AChosenUtf16IsDroppedForAFileThatIsNone;
var
  Document: TTyDocument;
  Path: string;
begin
  Path := FileOf('ab'#10'c');
  Document := TTyDocument.Load(Path);
  try
    Document.WriteAs(TextCoding(teUtf16Le));
    Document.Save;
    WriteTestFile(Path, 'ab'#10'c');
    Document.Reload;
    AssertTrue('git put the plain file back', Document.Text =
      UnicodeString('ab'#10'c'));
    AssertEquals(Ord(teUtf8), Ord(Document.Encoding));
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.ACodePageChosenOverUtf8StaysChosen;
var
  Document: TTyDocument;
  Path, Reason: string;
begin
  Path := FileOf(#$E4#$B8#$AD#$E4#$B8#$AD);
  Document := TTyDocument.Load(Path);
  try
    AssertTrue(Reason, Document.ReadAs(TextCoding(teCodePage, 936),
      Reason));
    WriteTestFile(Path, #$E4#$B8#$AD#$E4#$B8#$AD#$E4#$B8#$AD#$E4#$B8#$AD);
    Document.Reload;
    AssertEquals('the choice was made against UTF-8 and still holds', 936,
      Document.Coding.CodePage);
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.AFileWithZeroBytesIsBinary;
var
  Document: TTyDocument;
begin
  Document := TTyDocument.Load(FileOf('ab'#0'c'));
  try
    AssertEquals('it is not edited as text', Ord(teUnsupported),
      Ord(Document.Encoding));
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.AChosenLineEndingIsWritten;
var
  Document: TTyDocument;
  Path: string;
begin
  Path := FileOf('a'#10'b'#10);
  Document := TTyDocument.Load(Path);
  try
    Document.SetLineEnding(tleCrLf);
    AssertTrue('there is something to save', Document.Modified);
    Document.Save;
    AssertTrue('the lines end as chosen',
      Same(ReadTestFile(Path),
      'a'#13#10'b'#13#10));
  finally
    Document.Free;
  end;
end;

procedure TEncodingsTests.MixedLineEndingsCanBeSettled;
var
  Document: TTyDocument;
  Path: string;
begin
  Path := FileOf('a'#13#10'b'#10);
  Document := TTyDocument.Load(Path);
  try
    Document.ReplaceText('a'#13#10'c'#10);
    AssertFalse('mixed line ends cannot be saved', Document.CanSave);
    Document.SetLineEnding(tleLf);
    AssertTrue('chosen ones can', Document.CanSave);
    Document.Save;
    AssertTrue('all lines end the same way',
      Same(ReadTestFile(Path),
      'a'#10'c'#10));
  finally
    Document.Free;
  end;
end;

initialization
  RegisterTest(TEncodingsTests);
end.
