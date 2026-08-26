unit test_lazbuild_output;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.build.diagnostics;

type
  TLazBuildOutputTests = class(TTestCase)
  private
    FTranscript: TStringList;
    function ParsedCount: Integer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TranscriptIsCommitted;
    procedure ExactlyOneLineIsANavigableDiagnostic;
    procedure TheAbsolutePathDiagnosticIsAccepted;
    procedure TheColumnlessFatalLineIsRejected;
    procedure ChineseEnvelopeLinesAreRejected;
    procedure NumberedInfoAndHintLinesAreRejected;
  end;

implementation

procedure TLazBuildOutputTests.SetUp;
begin
  inherited SetUp;
  FTranscript := TStringList.Create;
  FTranscript.LoadFromFile(LazBuildFixturePath('failing-project.txt'));
end;

procedure TLazBuildOutputTests.TearDown;
begin
  FTranscript.Free;
  inherited TearDown;
end;

function TLazBuildOutputTests.ParsedCount: Integer;
var
  Diagnostic: TCompilerDiagnostic;
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to FTranscript.Count - 1 do
    if TCompilerDiagnosticParser.TryParse(FTranscript[Index], Diagnostic) then
      Inc(Result);
end;

procedure TLazBuildOutputTests.TranscriptIsCommitted;
begin
  AssertTrue('The captured transcript must be committed',
    FileExists(LazBuildFixturePath('failing-project.txt')));
  AssertTrue('The transcript must not be empty', FTranscript.Count > 0);
end;

procedure TLazBuildOutputTests.ExactlyOneLineIsANavigableDiagnostic;
begin
  AssertEquals('Exactly one line in the transcript is a navigable diagnostic',
    1, ParsedCount);
end;

procedure TLazBuildOutputTests.TheAbsolutePathDiagnosticIsAccepted;
var
  Diagnostic: TCompilerDiagnostic;
  Found: Boolean;
  Index: Integer;
begin
  Found := False;
  for Index := 0 to FTranscript.Count - 1 do
    if TCompilerDiagnosticParser.TryParse(FTranscript[Index], Diagnostic) then
    begin
      Found := True;
      Break;
    end;
  AssertTrue('The transcript must contain one parsable diagnostic', Found);
  AssertEquals('The severity is Error', Ord(cdsError),
    Ord(Diagnostic.Severity));
  AssertEquals('The line is the one FPC reported', 6, Diagnostic.Line);
  AssertEquals('The column is the one FPC reported', 3, Diagnostic.Column);
  AssertEquals('lazbuild reports an absolute path',
    'D:\work\demo\generated.lpr', Diagnostic.FileName);
  AssertTrue('The message survives verbatim',
    Pos('ThisIdentifierDoesNotExist', Diagnostic.MessageText) > 0);
end;

procedure TLazBuildOutputTests.TheColumnlessFatalLineIsRejected;
var
  Diagnostic: TCompilerDiagnostic;
  Index: Integer;
begin
  for Index := 0 to FTranscript.Count - 1 do
    if Pos('There were 1 errors compiling module', FTranscript[Index]) > 0 then
    begin
      AssertFalse('A line with no column is not a navigable diagnostic',
        TCompilerDiagnosticParser.TryParse(FTranscript[Index], Diagnostic));
      Exit;
    end;
  Fail('The transcript must contain the columnless Fatal line');
end;

procedure TLazBuildOutputTests.ChineseEnvelopeLinesAreRejected;
var
  Diagnostic: TCompilerDiagnostic;
  Index: Integer;
  Seen: Integer;
begin
  Seen := 0;
  for Index := 0 to FTranscript.Count - 1 do
    if Pos('(lazarus)', FTranscript[Index]) > 0 then
    begin
      Inc(Seen);
      AssertFalse('A lazarus envelope line is not a diagnostic',
        TCompilerDiagnosticParser.TryParse(FTranscript[Index], Diagnostic));
    end;
  AssertTrue('The transcript must contain lazarus envelope lines', Seen > 0);
  AssertTrue('The transcript must keep its Chinese envelope text',
    Pos('Execute Title="', FTranscript.Text) > 0);
end;

procedure TLazBuildOutputTests.NumberedInfoAndHintLinesAreRejected;
var
  Diagnostic: TCompilerDiagnostic;
  Index: Integer;
  Seen: Integer;
begin
  Seen := 0;
  for Index := 0 to FTranscript.Count - 1 do
    if (Pos('(11030)', FTranscript[Index]) > 0) or
      (Pos('(1002)', FTranscript[Index]) > 0) or
      (Pos('(3104)', FTranscript[Index]) > 0) or
      (Pos('(1018)', FTranscript[Index]) > 0) then
    begin
      Inc(Seen);
      AssertFalse('A numbered envelope line is not a navigable diagnostic',
        TCompilerDiagnosticParser.TryParse(FTranscript[Index], Diagnostic));
    end;
  AssertTrue('The transcript must contain numbered envelope lines', Seen > 0);
end;

initialization
  RegisterTest(TLazBuildOutputTests);

end.
