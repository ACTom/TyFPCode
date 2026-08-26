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

initialization
  RegisterTest(TLpiFileTests);

end.
