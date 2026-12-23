unit test_backgroundsearch;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.backgroundsearch, tyfpcode.core.workspacesearch,
  test_support;

type
  TBackgroundSearchTests = class(TTestCase)
  private
    FRoot: string;
    FSearch: TTyBackgroundSearch;
    function Answer: TTyWorkspaceSearchReport;
    function RequestFor(const ANeedle: string;
      AFiles: Integer): TTyWorkspaceSearchRequest;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnAnswerIsTakenOnce;
    procedure StartingReturnsBeforeTheFilesAreRead;
    procedure OnlyTheLastSearchIsAnswered;
    procedure ASupersededSearchStopsBetweenFiles;
    procedure FreeingARunningSearchEndsIt;
    procedure NothingIsPendingBeforeTheFirstSearch;
  end;

implementation

const
  AnswerDeadlineMs = QWord(60000);
  ManyFiles = 4000;

procedure TBackgroundSearchTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('background-search'));
  WriteTestFile(FRoot + 'one.pas', 'unit one;'#10'needleone'#10);
  WriteTestFile(FRoot + 'two.pas', 'unit two;'#10'needletwo'#10);
  FSearch := TTyBackgroundSearch.Create;
end;

procedure TBackgroundSearchTests.TearDown;
var
  Failed: string;
begin
  FSearch.Free;
  FSearch := nil;
  AssertTrue('the test tree is removed',
    RemoveTestTree(FRoot, TestTreeRemovalDeadlineMs, Failed));
  inherited TearDown;
end;

function TBackgroundSearchTests.RequestFor(const ANeedle: string;
  AFiles: Integer): TTyWorkspaceSearchRequest;
var
  Index: Integer;
begin
  Result := Default(TTyWorkspaceSearchRequest);
  Result.Needle := UnicodeString(ANeedle);
  SetLength(Result.Paths, AFiles + 2);
  SetLength(Result.OpenDocuments, 1);
  Result.OpenDocuments[0].Path := FRoot + 'open.pas';
  Result.OpenDocuments[0].Text := 'needleopen';
  Result.Paths[0] := FRoot + 'one.pas';
  Result.Paths[1] := FRoot + 'two.pas';
  for Index := 2 to High(Result.Paths) do
    Result.Paths[Index] := FRoot + 'missing' + IntToStr(Index) + '.pas';
end;

function TBackgroundSearchTests.Answer: TTyWorkspaceSearchReport;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + AnswerDeadlineMs;
  while not FSearch.TryTake(Result) do
  begin
    AssertTrue('the search answers in time', GetTickCount64 < Deadline);
    Sleep(1);
  end;
end;

procedure TBackgroundSearchTests.AnAnswerIsTakenOnce;
var
  Report: TTyWorkspaceSearchReport;
begin
  FSearch.Start(RequestFor('needle', 0));
  AssertTrue('a started search is pending', FSearch.Pending);
  Report := Answer;
  AssertEquals('both files are searched', 2, Length(Report.Results));
  AssertFalse('a taken answer is no longer pending', FSearch.Pending);
  AssertFalse('and is not given twice', FSearch.TryTake(Report));
end;

procedure TBackgroundSearchTests.StartingReturnsBeforeTheFilesAreRead;
var
  Report: TTyWorkspaceSearchReport;
begin
  FSearch.Start(RequestFor('needle', ManyFiles));
  AssertFalse('the caller goes on while the files are read',
    FSearch.TryTake(Report));
  AssertEquals('the answer follows', 2, Length(Answer.Results));
end;

procedure TBackgroundSearchTests.OnlyTheLastSearchIsAnswered;
var
  Report: TTyWorkspaceSearchReport;
begin
  FSearch.Start(RequestFor('needleone', ManyFiles));
  FSearch.Start(RequestFor('needletwo', 0));
  Report := Answer;
  AssertEquals('one hit', 1, Length(Report.Results));
  AssertEquals('of the last needle', FRoot + 'two.pas',
    Report.Results[0].Path);
  AssertFalse('the first search never answers', FSearch.Pending);
end;

procedure TBackgroundSearchTests.ASupersededSearchStopsBetweenFiles;
var
  Report: TTyWorkspaceSearchReport;
  Request: TTyWorkspaceSearchRequest;
begin
  Request := RequestFor('needle', 0);
  Report := TTyWorkspaceSearch.Run(Request, @FSearch.Pending);
  AssertEquals('a search nobody waits for reads no file', 0,
    Length(Report.Results));
end;

procedure TBackgroundSearchTests.FreeingARunningSearchEndsIt;
begin
  FSearch.Start(RequestFor('needle', ManyFiles));
  FreeAndNil(FSearch);
  AssertTrue('the files are free again',
    DeleteFile(FRoot + 'one.pas') and DeleteFile(FRoot + 'two.pas'));
end;

procedure TBackgroundSearchTests.NothingIsPendingBeforeTheFirstSearch;
var
  Report: TTyWorkspaceSearchReport;
begin
  AssertFalse('nothing is asked', FSearch.Pending);
  AssertFalse('nothing is answered', FSearch.TryTake(Report));
end;

initialization
  RegisterTest(TBackgroundSearchTests);

end.
