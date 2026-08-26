unit test_lpifile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.lazarus.lpifile;

type
  TLpiFileTests = class(TTestCase)
  published
    procedure CorpusIsPresentAndCarriesItsEncodingVariants;
    procedure LoadKeepsEveryOriginalByte;
    procedure LoadExposesTheParsedDocument;
    procedure LoadOfMalformedXmlReportsAndDoesNotRaise;
    procedure LoadOfMissingFileReportsNotFound;
    procedure OpeningWritesZeroBytes;
  end;

implementation

procedure TLpiFileTests.CorpusIsPresentAndCarriesItsEncodingVariants;
var
  Bytes: RawByteString;
begin
  AssertTrue('lazarus_generated.lpi must be committed',
    FileExists(LpiFixturePath('lazarus_generated.lpi')));
  AssertTrue('hand_written.lpi must be committed',
    FileExists(LpiFixturePath('hand_written.lpi')));
  AssertTrue('unknown_content.lpi must be committed',
    FileExists(LpiFixturePath('unknown_content.lpi')));
  AssertTrue('build_modes.lpi must be committed',
    FileExists(LpiFixturePath('build_modes.lpi')));

  Bytes := ReadTestFile(LpiFixturePath('utf8_bom.lpi'));
  AssertEquals('utf8_bom.lpi must start with a UTF-8 BOM',
    RawByteString(#$EF#$BB#$BF), Copy(Bytes, 1, 3));

  Bytes := ReadTestFile(LpiFixturePath('lf_no_final_newline.lpi'));
  AssertEquals('lf_no_final_newline.lpi must contain no CR byte', 0,
    Pos(#13, Bytes));
  AssertTrue('lf_no_final_newline.lpi must not end with a newline',
    Copy(Bytes, Length(Bytes), 1) <> #10);

  Bytes := ReadTestFile(LpiFixturePath('hand_written.lpi'));
  AssertTrue('hand_written.lpi must keep a collapsed one-line element',
    Pos('<Item1><PackageName', Bytes) > 0);
end;

procedure TLpiFileTests.LoadKeepsEveryOriginalByte;
var
  LpiFile: TTyLpiFile;
begin
  LpiFile := TTyLpiFile.Create;
  try
    AssertTrue('A valid fixture must load',
      LpiFile.LoadFromFile(LpiFixturePath('hand_written.lpi')));
    AssertTrue('A loaded file must be valid', LpiFile.IsValid);
    AssertEquals('The original bytes must be kept verbatim',
      ReadTestFile(LpiFixturePath('hand_written.lpi')),
      LpiFile.OriginalBytes);
  finally
    LpiFile.Free;
  end;
end;

procedure TLpiFileTests.LoadExposesTheParsedDocument;
var
  LpiFile: TTyLpiFile;
begin
  LpiFile := TTyLpiFile.Create;
  try
    AssertTrue('A valid fixture must load',
      LpiFile.LoadFromFile(LpiFixturePath('build_modes.lpi')));
    AssertEquals('The document root must be CONFIG', 'CONFIG',
      LpiFile.Document.DocumentElement.NodeName);
  finally
    LpiFile.Free;
  end;
end;

procedure TLpiFileTests.LoadOfMalformedXmlReportsAndDoesNotRaise;
var
  FailedPath: string;
  LpiFile: TTyLpiFile;
  Path: string;
  Root: string;
begin
  Root := CreateTestDirectory('tyfpcode-lpi-malformed-');
  try
    Path := IncludeTrailingPathDelimiter(Root) + 'broken.lpi';
    WriteTestFile(Path, '<?xml version="1.0"?>' + #13#10 + '<CONFIG>' + #13#10);
    LpiFile := TTyLpiFile.Create;
    try
      AssertFalse('A malformed file must not load',
        LpiFile.LoadFromFile(Path));
      AssertFalse('A malformed file must not be valid', LpiFile.IsValid);
      AssertTrue('The reason must name the file',
        Pos('broken.lpi', LpiFile.ErrorReason) > 0);
    finally
      LpiFile.Free;
    end;
  finally
    AssertTrue('The fixture tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

procedure TLpiFileTests.LoadOfMissingFileReportsNotFound;
var
  LpiFile: TTyLpiFile;
begin
  LpiFile := TTyLpiFile.Create;
  try
    AssertFalse('A missing file must not load',
      LpiFile.LoadFromFile(LpiFixturePath('there_is_no_such.lpi')));
    AssertTrue('The reason must say the file was not found',
      Pos('not found', LpiFile.ErrorReason) > 0);
  finally
    LpiFile.Free;
  end;
end;

procedure TLpiFileTests.OpeningWritesZeroBytes;
var
  FailedPath: string;
  LpiFile: TTyLpiFile;
  Original: RawByteString;
  Path: string;
  Root: string;
begin
  Root := CreateTestDirectory('tyfpcode-lpi-zerobyte-');
  try
    Path := IncludeTrailingPathDelimiter(Root) + 'copy.lpi';
    CopyTestFile(LpiFixturePath('unknown_content.lpi'), Path);
    Original := ReadTestFile(Path);

    AssertEquals('The copy must be made read-only', 0,
      FileSetAttr(Path, faReadOnly));
    try
      LpiFile := TTyLpiFile.Create;
      try
        AssertTrue('A read-only project file must still open',
          LpiFile.LoadFromFile(Path));
        AssertEquals('The reason must stay empty on success', '',
          LpiFile.ErrorReason);
      finally
        LpiFile.Free;
      end;
    finally
      AssertEquals('The copy must be made writable again', 0,
        FileSetAttr(Path, 0));
    end;

    AssertEquals('Opening must not change one byte', Original,
      ReadTestFile(Path));
  finally
    AssertTrue('The fixture tree must be removable',
      RemoveTestTree(Root, GetTickCount64 + TestTreeRemovalDeadlineMs,
        FailedPath));
  end;
end;

initialization
  RegisterTest(TLpiFileTests);

end.
