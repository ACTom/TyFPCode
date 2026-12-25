unit test_patterns;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.find,
  tyfpcode.core.filemasks, tyfpcode.core.backgroundjob;

type
  TPatternsTests = class(TTestCase)
  private
    FFinder: TTyFinder;
    function Found(const AText, APattern: UnicodeString;
      AOptions: TTyFindOptions = []): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure APatternFindsItsMatchesLineByLine;
    procedure CaseAndWholeWordHoldForPatterns;
    procedure ChineseTextIsFoundByItsCharacters;
    procedure AWrongPatternSaysWhy;
    procedure GroupsStandInTheReplacement;
    procedure NextAndPreviousGoRound;
    procedure PlainTextIsNotAPattern;
    procedure MasksTakeAndLeaveOut;
    procedure AJobIsOvertakenAndAbandoned;
    procedure AFailedJobRaisesItsReason;
  end;

implementation

type
  TWaitingJob = class(TTyJob)
  public
    Name: string;
    Began: Boolean;
    MayEnd: Boolean;
    Fails: Boolean;
    SawCancel: Boolean;
    procedure Run; override;
  end;

procedure TWaitingJob.Run;
begin
  Began := True;
  if Fails then
    raise Exception.Create('no such luck');
  while not MayEnd and StillWanted do
    Sleep(1);
  SawCancel := not StillWanted;
end;

procedure TPatternsTests.SetUp;
begin
  FFinder := TTyFinder.Create;
end;

procedure TPatternsTests.TearDown;
begin
  FFinder.Free;
end;

function TPatternsTests.Found(const AText, APattern: UnicodeString;
  AOptions: TTyFindOptions): string;
var
  Match: TTyFindMatch;
begin
  Result := '';
  FFinder.Text := AText;
  for Match in FFinder.FindAll(APattern, AOptions + [tfoPattern]) do
    Result := Result + Format('%d:%d+%d ', [Match.Line, Match.Column,
      Match.Length]);
  Result := Trim(Result);
end;

procedure TPatternsTests.APatternFindsItsMatchesLineByLine;
begin
  AssertEquals('letters and digits', '1:1+2 2:3+3',
    Found('a1 b'#10'x b22', '[a-z]\d+'));
  AssertEquals('the start of each line', '1:1+1 2:1+1 3:1+1',
    Found('ab'#13#10'ac'#13#10'ad', '^a'));
  AssertEquals('the end of each line', '1:2+1 2:2+1',
    Found('ab'#13#10'ab'#13#10, 'b$'));
  AssertEquals('no match crosses a line', '1:1+2 2:1+2',
    Found('ab'#10'cd', '[^x]+'));
  AssertEquals('an empty match is none', '1:2+1', Found('xax', 'a*'));
  AssertEquals('the offset counts from the text''s start', 5,
    FFinder.FindAll('a', [tfoPattern])[0].Offset + 3);
end;

procedure TPatternsTests.CaseAndWholeWordHoldForPatterns;
begin
  AssertEquals('any case', '1:1+2 1:4+2', Found('ab AB', 'a.'));
  AssertEquals('this case', '1:1+2', Found('ab AB', 'a.',
    [tfoCaseSensitive]));
  AssertEquals('whole words', '1:5+1', Found('ab1 c', '[abc]',
    [tfoWholeWord]));
end;

procedure TPatternsTests.ChineseTextIsFoundByItsCharacters;
begin
  AssertEquals('a dot is one character', '1:2+2',
    Found('a'#$4E2D#$6587'b', #$4E2D'.'));
  AssertEquals('a set of characters', '1:1+2',
    Found(#$4E2D#$6587'b', '['#$4E2D#$6587']+'));
end;

procedure TPatternsTests.AWrongPatternSaysWhy;
begin
  AssertEquals('nothing is found', '', Found('a(b', '(a'));
  AssertTrue('there is a reason', FFinder.Problem <> '');
  AssertEquals('the reason is plain', 0,
    Pos('TRegExpr', FFinder.Problem));
  AssertEquals('it is the same when asked ahead', FFinder.Problem,
    PatternProblem('(a', [tfoPattern]));
  AssertEquals('plain text is never wrong', '', PatternProblem('(a', []));
  Found('a', 'a');
  AssertEquals('the reason goes', '', FFinder.Problem);
end;

procedure TPatternsTests.GroupsStandInTheReplacement;
begin
  FFinder.Text := 'x := y;'#10'long := short;';
  AssertEquals('both are replaced', 2, FFinder.ReplaceAll(
    '(\w+) := (\w+)', '$2 := $1', [tfoPattern]));
  AssertTrue('the groups changed places',
    FFinder.Text = 'y := x;'#10'short := long;');
  FFinder.Text := 'aaa';
  AssertEquals('plain text', 3, FFinder.ReplaceAll('a', '$1', []));
  AssertTrue('a dollar is a dollar in plain text',
    FFinder.Text = '$1$1$1');
end;

procedure TPatternsTests.NextAndPreviousGoRound;
var
  Match: TTyFindMatch;
begin
  FFinder.Text := 'a1'#10'a2'#10'a3';
  AssertTrue(FFinder.FindNext('a\d', [tfoPattern], 2, 2, Match));
  AssertEquals('the next', 3, Match.Line);
  AssertTrue(FFinder.FindNext('a\d', [tfoPattern], 3, 2, Match));
  AssertEquals('round to the first', 1, Match.Line);
  AssertTrue(FFinder.FindPrevious('a\d', [tfoPattern], 2, 1, Match));
  AssertEquals('the one before', 1, Match.Line);
  AssertTrue(FFinder.FindPrevious('a\d', [tfoPattern], 1, 1, Match));
  AssertEquals('round to the last', 3, Match.Line);
  AssertEquals('all are counted', 3, FFinder.CountAll('a\d', [tfoPattern]));
end;

procedure TPatternsTests.PlainTextIsNotAPattern;
begin
  FFinder.Text := 'a.b axb';
  AssertEquals('a dot is a dot', 1, Length(FFinder.FindAll('a.b', [])));
end;

procedure TPatternsTests.MasksTakeAndLeaveOut;

  procedure Check(const AMasks, APath: string; AExpected: Boolean);
  var
    Masks: TTyFileMasks;
  begin
    Masks := TTyFileMasks.Create(AMasks);
    try
      AssertEquals('"' + AMasks + '" and ' + APath, AExpected,
        Masks.Matches(APath));
    finally
      Masks.Free;
    end;
  end;

begin
  Check('', 'C:\a\Unit1.pas', True);
  Check('*.pas', 'C:\a\Unit1.pas', True);
  Check('*.pas', 'C:\a\unit1.lfm', False);
  Check('*.lfm; *.PAS', 'C:\a\Unit1.pas', True);
  Check('unit?.pas', 'C:\a\Unit1.pas', True);
  Check('-*.lfm', 'C:\a\Unit1.pas', True);
  Check('-*.lfm', 'C:\a\Unit1.lfm', False);
  Check('*.pas;-*\tests\*', 'C:\a\tests\t.pas', False);
  Check('src/*.pas', 'C:\a\src\ui\t.pas', True);
  Check('src/*.pas', 'C:\a\ide\t.pas', False);
  Check('.pas', 'C:\a\t.pas', True);
end;

procedure TPatternsTests.AJobIsOvertakenAndAbandoned;
var
  Job: TTyJob;
  Jobs: TTyBackgroundJobs;
  Since: QWord;
  Slow, Quick: TWaitingJob;
begin
  Jobs := TTyBackgroundJobs.Create;
  try
    AssertFalse('nothing to wait for', Jobs.Pending);
    Slow := TWaitingJob.Create;
    Slow.Name := 'slow';
    Jobs.Start(Slow);
    AssertTrue('something to wait for', Jobs.Pending);
    AssertFalse('it is not ready', Jobs.TryTake(Job));
    Since := GetTickCount64;
    while not Slow.Began and (GetTickCount64 - Since < 5000) do
      Sleep(1);
    AssertTrue('it runs when the next one comes', Slow.Began);
    Quick := TWaitingJob.Create;
    Quick.Name := 'quick';
    Quick.MayEnd := True;
    Jobs.Start(Quick);
    AssertTrue('the later one comes', Jobs.TakeWithin(5000, Job));
    AssertEquals('by its name', 'quick', TWaitingJob(Job).Name);
    AssertFalse('nobody overtook it', TWaitingJob(Job).SawCancel);
    Job.Free;
    AssertFalse('all is taken', Jobs.Pending);
    Slow := TWaitingJob.Create;
    Jobs.Start(Slow);
    Jobs.Forget;
    AssertFalse('a forgotten one is not waited for', Jobs.Pending);
  finally
    Since := GetTickCount64;
    Jobs.Free;
  end;
  AssertTrue('the end does not wait long', GetTickCount64 - Since < 1500);
end;

procedure TPatternsTests.AFailedJobRaisesItsReason;
var
  Failing: TWaitingJob;
  Job: TTyJob;
  Jobs: TTyBackgroundJobs;
  Reason: string;
begin
  Jobs := TTyBackgroundJobs.Create;
  try
    Failing := TWaitingJob.Create;
    Failing.Fails := True;
    Jobs.Start(Failing);
    Reason := '';
    try
      Jobs.TakeWithin(5000, Job);
    except
      on E: ETyBackgroundJob do
        Reason := E.Message;
    end;
    AssertEquals('no such luck', Reason);
    AssertFalse('it is over', Jobs.Pending);
  finally
    Jobs.Free;
  end;
end;

initialization
  RegisterTest(TPatternsTests);
end.
