unit test_lpiroundtrip;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.lazarus.lpifile;

type
  TLpiRoundTripTests = class(TTestCase)
  private
    FRoot: string;
    function RoundTrip(const AFixtureName: string): Boolean;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure LazarusGeneratedSurvivesUnchanged;
    procedure HandWrittenSurvivesUnchanged;
    procedure UnknownContentSurvivesUnchanged;
    procedure BuildModesSurviveUnchanged;
    procedure LineFeedWithoutFinalNewlineSurvivesUnchanged;
    procedure ByteOrderMarkSurvivesUnchanged;
    procedure ModernListsSurviveUnchanged;
    procedure CountOnParentSurvivesUnchanged;
  end;

implementation

procedure TLpiRoundTripTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-lpi-roundtrip-');
end;

procedure TLpiRoundTripTests.TearDown;
var
  FailedPath: string;
begin
  AssertTrue('The round-trip tree must be removable',
    RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TLpiRoundTripTests.RoundTrip(const AFixtureName: string): Boolean;
var
  LpiFile: TTyLpiFile;
  Original: RawByteString;
  WorkingPath: string;
begin
  WorkingPath := IncludeTrailingPathDelimiter(FRoot) + AFixtureName;
  CopyTestFile(LpiFixturePath(AFixtureName), WorkingPath);
  Original := ReadTestFile(WorkingPath);

  LpiFile := TTyLpiFile.Create;
  try
    AssertTrue(AFixtureName + ' must load',
      LpiFile.LoadFromFile(WorkingPath));
    AssertTrue(AFixtureName + ' must save unchanged',
      LpiFile.SaveUnchangedTo(WorkingPath));
  finally
    LpiFile.Free;
  end;

  AssertEquals(AFixtureName + ' must be byte-identical after a no-op save',
    Original, ReadTestFile(WorkingPath));
  Result := True;
end;

procedure TLpiRoundTripTests.LazarusGeneratedSurvivesUnchanged;
begin
  AssertTrue(RoundTrip('lazarus_generated.lpi'));
end;

procedure TLpiRoundTripTests.HandWrittenSurvivesUnchanged;
begin
  AssertTrue(RoundTrip('hand_written.lpi'));
end;

procedure TLpiRoundTripTests.UnknownContentSurvivesUnchanged;
begin
  AssertTrue(RoundTrip('unknown_content.lpi'));
end;

procedure TLpiRoundTripTests.BuildModesSurviveUnchanged;
begin
  AssertTrue(RoundTrip('build_modes.lpi'));
end;

procedure TLpiRoundTripTests.LineFeedWithoutFinalNewlineSurvivesUnchanged;
begin
  AssertTrue(RoundTrip('lf_no_final_newline.lpi'));
end;

procedure TLpiRoundTripTests.ByteOrderMarkSurvivesUnchanged;
begin
  AssertTrue(RoundTrip('utf8_bom.lpi'));
end;

procedure TLpiRoundTripTests.ModernListsSurviveUnchanged;
begin
  AssertTrue(RoundTrip('modern_lists.lpi'));
end;

procedure TLpiRoundTripTests.CountOnParentSurvivesUnchanged;
begin
  AssertTrue(RoundTrip('count_on_parent.lpi'));
end;

initialization
  RegisterTest(TLpiRoundTripTests);

end.
