unit test_testsession;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.process,
  tyfpcode.test.session;

type
  TTestSessionTests = class(TTestCase)
  private
    FSession: TTyTestSession;
    function Shown: string;
    function Spec: TProcessSpec;
    procedure ListAll;
    procedure RunThese(const ANames: array of string);
    procedure WaitForEnd;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheProgramListsItsTests;
    procedure ResultsComeWithTheirMessages;
    procedure StatesAppearWhileTheProgramRuns;
    procedure AProgramThatDiesNamesTheTestItWasIn;
    procedure AProgramThatTalksStillGivesItsResults;
    procedure StoppingLeavesTheRestNotRun;
    procedure ASecondListKeepsWhatIsKnown;
    procedure AProgramWithoutTestsSaysWhatItWrote;
    procedure AMissingProgramIsRefused;
    procedure WhatFollowsTheListIsLeftOut;
    procedure CharactersXmlForbidsLoseNoResults;
    procedure TheProgramEndsWithItsSession;
  end;

function SampleTestProgram: string;
function SampleTestFolder: string;

implementation

uses
  Process, test_support;

const
  RealCompilerPath = 'C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe';
  LongestWait = QWord(30000);

var
  CompiledProgram: string;
  ProgramFolder: string;

function SampleTestFolder: string;
begin
  Result := ExpandFileName(TestsDirectory + 'fixtures' + PathDelim +
    'testing' + PathDelim);
end;

function SampleTestProgram: string;
var
  Output: string;
begin
  if CompiledProgram <> '' then
    Exit(CompiledProgram);
  ProgramFolder := CreateTestDirectory('tyfpcode-tests-');
  if not RunCommand(RealCompilerPath, ['-MObjFPC', '-Sh', '-gw3', '-gl',
    '-FE' + ProgramFolder, '-FU' + ProgramFolder,
    SampleTestFolder + 'sample.lpr'], Output, [poNoConsole]) then
    raise Exception.Create('the test program did not compile: ' + Output);
  CompiledProgram := IncludeTrailingPathDelimiter(ProgramFolder) +
    'sample.exe';
  Result := CompiledProgram;
end;

procedure RemoveProgramFolder;
var
  FailedPath: string;
begin
  if ProgramFolder <> '' then
    RemoveTestTree(ProgramFolder, GetTickCount64 + 30000, FailedPath);
end;

procedure TTestSessionTests.SetUp;
begin
  inherited SetUp;
  FSession := TTyTestSession.Create(TTyProcessTreeFactory.Create);
end;

procedure TTestSessionTests.TearDown;
begin
  FreeAndNil(FSession);
  inherited TearDown;
end;

function TTestSessionTests.Spec: TProcessSpec;
begin
  Result := Default(TProcessSpec);
  Result.Executable := SampleTestProgram;
  Result.WorkingDirectory := ExtractFileDir(Result.Executable);
end;

procedure TTestSessionTests.WaitForEnd;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + LongestWait;
  while (FSession.Phase <> tepIdle) and (GetTickCount64 < Deadline) do
  begin
    FSession.Poll;
    Sleep(5);
  end;
  AssertTrue('the program ends', FSession.Phase = tepIdle);
end;

procedure TTestSessionTests.ListAll;
begin
  AssertTrue(FSession.Reason, FSession.List(Spec));
  WaitForEnd;
  AssertEquals('', FSession.Reason);
end;

procedure TTestSessionTests.RunThese(const ANames: array of string);
var
  Name: string;
  Numbers: TTyTestNumbers;
  Row: Integer;
begin
  Numbers := nil;
  for Row := 0 to High(FSession.Rows) do
    for Name in ANames do
      if (FSession.Rows[Row].Suite = Name) or
        (FSession.Rows[Row].Suite + '.' + FSession.Rows[Row].Name =
        Name) then
        Numbers := Concat(Numbers, [Row]);
  AssertTrue('it starts: ' + FSession.Reason, FSession.Run(Spec, Numbers));
end;

function TTestSessionTests.Shown: string;
const
  Marks: array[TTyTestState] of string = ('', ' waits', ' runs', ' passed',
    ' failed', ' error', ' ignored', ' not run');
var
  Row: TTyTestRow;
begin
  Result := '';
  for Row in FSession.Rows do
    if Row.State <> tesUnknown then
      Result := Result + Row.Name + Marks[Row.State] + '|';
end;

procedure TTestSessionTests.TheProgramListsItsTests;
begin
  ListAll;
  AssertEquals(13, Length(FSession.Rows));
  AssertEquals('TGoodTests', FSession.Rows[0].Suite);
  AssertEquals('Adds', FSession.Rows[0].Name);
  AssertEquals('TTalkingTests', FSession.Rows[11].Suite);
  AssertTrue(FSession.IsListed);
  AssertEquals('nothing was run', '', Shown);
end;

procedure TTestSessionTests.ResultsComeWithTheirMessages;
var
  Failed, Raised: TTyTestRow;
begin
  ListAll;
  RunThese(['TBadTests', 'TGoodTests.Waits']);
  WaitForEnd;
  AssertEquals('the results are read', '', FSession.Reason);
  AssertEquals('Waits passed|Fails failed|Raises error|IsLeftOut ignored|' +
    'Passes passed|', Shown);
  AssertTrue('it took its time', FSession.Rows[2].Milliseconds >= 250);
  Failed := FSession.Rows[FSession.IndexOf('TBadTests', 'Fails')];
  AssertEquals('"the sum <of> two" expected: <5> but was: <4>',
    Failed.Message);
  Raised := FSession.Rows[FSession.IndexOf('TBadTests', 'Raises')];
  AssertEquals('not a number', Raised.Message);
  AssertEquals('EConvertError', Raised.ExceptionClass);
  AssertEquals(1, FSession.CountOf(tesFailed));
  AssertEquals('the failed ones can be run again', 2, Length(
    FSession.NumbersOf([tesFailed, tesError])));
end;

procedure TTestSessionTests.StatesAppearWhileTheProgramRuns;
var
  Deadline: QWord;
  Seen: string;
begin
  ListAll;
  RunThese(['TGoodTests']);
  Seen := '';
  Deadline := GetTickCount64 + LongestWait;
  while (FSession.Phase <> tepIdle) and (GetTickCount64 < Deadline) do
  begin
    FSession.Poll;
    if (FSession.Phase = tepRunning) and (Pos(Shown, Seen) = 0) then
      Seen := Seen + Shown + ' ';
    Sleep(2);
  end;
  AssertTrue('the third runs while two have passed: ' + Seen,
    Pos('Adds passed|Subtracts passed|Waits runs|', Seen) > 0);
  AssertEquals('Adds passed|Subtracts passed|Waits passed|', Shown);
  AssertEquals(3, FSession.Done);
end;

procedure TTestSessionTests.AProgramThatDiesNamesTheTestItWasIn;
var
  Died: TTyTestRow;
begin
  ListAll;
  RunThese(['TBadTests.Fails', 'TDyingTests']);
  WaitForEnd;
  AssertEquals('Fails failed|ComesBefore passed|Dies error|' +
    'ComesAfter not run|', Shown);
  Died := FSession.Rows[FSession.IndexOf('TDyingTests', 'Dies')];
  AssertTrue(Died.Message, Pos('exit code 7', Died.Message) > 0);
  AssertTrue('and the reason is told', Pos('7', FSession.Reason) > 0);
  AssertTrue('a message that was lost is told too', FSession.Rows[
    FSession.IndexOf('TBadTests', 'Fails')].Message <> '');
end;

procedure TTestSessionTests.AProgramThatTalksStillGivesItsResults;
begin
  ListAll;
  RunThese(['TTalkingTests']);
  WaitForEnd;
  AssertTrue('its text is no progress', FSession.IsChatty);
  AssertEquals('Talks passed|TalksAndFails failed|', Shown);
  AssertTrue('and is kept', Pos('Every word counts.', FSession.Output) > 0);
end;

procedure TTestSessionTests.StoppingLeavesTheRestNotRun;
begin
  ListAll;
  RunThese(['Slow.TSlowTests', 'TTalkingTests']);
  FSession.Stop;
  WaitForEnd;
  AssertEquals('Talks not run|TalksAndFails not run|Sleeps not run|',
    Shown);
  AssertEquals('no error is made of it', 0, FSession.CountOf(tesError));
  AssertEquals('nor a reason', '', FSession.Reason);
end;

procedure TTestSessionTests.ASecondListKeepsWhatIsKnown;
begin
  ListAll;
  RunThese(['TGoodTests.Adds']);
  WaitForEnd;
  ListAll;
  AssertEquals('Adds passed|', Shown);
end;

procedure TTestSessionTests.AProgramWithoutTestsSaysWhatItWrote;
var
  Other: TProcessSpec;
begin
  Other := Spec;
  Other.Executable := RealCompilerPath;
  AssertTrue(FSession.List(Other));
  WaitForEnd;
  AssertTrue(FSession.Reason, Pos('did not list its tests',
    FSession.Reason) > 0);
  AssertFalse(FSession.IsListed);
end;

procedure TTestSessionTests.AMissingProgramIsRefused;
var
  Other: TProcessSpec;
begin
  Other := Spec;
  Other.Executable := ExtractFilePath(Other.Executable) + 'gone.exe';
  AssertFalse(FSession.List(Other));
  AssertTrue(FSession.Reason <> '');
  AssertTrue(FSession.Phase = tepIdle);
end;

procedure TTestSessionTests.WhatFollowsTheListIsLeftOut;
var
  Rows: TTyTestRows;
begin
  AssertTrue('the list is read', ReadTestList('Hello'#10 +
    '<?xml version="1.0" encoding="utf-8"?>'#10'<TestSuites>' +
    '<Suite Name="TFoo"><Test Name="Bar"/></Suite></TestSuites>'#10 +
    'Heap dump by heaptrc unit'#10'0 unfreed <blocks>'#10, Rows));
  AssertEquals(1, Length(Rows));
  AssertEquals('Bar', Rows[0].Name);
end;

procedure TTestSessionTests.CharactersXmlForbidsLoseNoResults;
var
  Rows: TTyTestRows;
begin
  AssertTrue('the results are read', ReadTestResults(
    '<?xml version="1.0" encoding="utf-8"?>'#10'<TestResults>' +
    '<TestListing><TestSuite Name="TFoo">' +
    '<Test Name="A" Result="Failed"><Message>raw '#7'!</Message></Test>' +
    '<Test Name="B" Result="Failed"><Message>named &#x1;!</Message></Test>'
    + '<Test Name="C" Result="Failed"><Message>other '#$C4#$E3'!' +
    '</Message></Test><Test Name="D" Result="OK"/>' +
    '</TestSuite></TestListing></TestResults>', Rows));
  AssertEquals(4, Length(Rows));
  AssertEquals('raw ?!', Rows[0].Message);
  AssertEquals('named ?!', Rows[1].Message);
  AssertEquals('D', Rows[3].Name);
end;

procedure TTestSessionTests.TheProgramEndsWithItsSession;
var
  Deadline: QWord;
  Other: TProcessSpec;
begin
  ListAll;
  Other := Spec;
  Other.Executable := ExtractFilePath(Other.Executable) + 'left.exe';
  CopyTestFile(Spec.Executable, Other.Executable);
  AssertTrue(FSession.Run(Other, [FSession.IndexOf('Slow.TSlowTests',
    'Sleeps')]));
  Sleep(300);
  AssertFalse('the program runs', DeleteFile(Other.Executable));
  FreeAndNil(FSession);
  Deadline := GetTickCount64 + 5000;
  while FileExists(Other.Executable) and (GetTickCount64 < Deadline) do
  begin
    DeleteFile(Other.Executable);
    Sleep(20);
  end;
  AssertFalse('it does not run on', FileExists(Other.Executable));
end;

initialization
  RegisterTest(TTestSessionTests);

finalization
  RemoveProgramFolder;
end.
