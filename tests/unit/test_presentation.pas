unit test_presentation;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.presentation;

type
  TPresentationTests = class(TTestCase)
  private
    FCenter: TTyToastCenter;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ToastsCapAtFiveKeepingNewest;
    procedure DismissRemovesOneToast;
    procedure ExpiryDropsOnlyStaleEntries;
    procedure ShelfRevealsOnlyOnFailedBuild;
    procedure StatusStaysEmptyWhenQuiet;
    procedure StatusNamesCountsWithSingularForms;
    procedure StatusNamesCountsWithPluralForms;
    procedure ProblemsStatusStaysEmptyWhenClean;
    procedure ProblemsStatusNamesErrorCounts;
    procedure ProblemsStatusNamesWarningCounts;
    procedure ProblemsStatusNamesBothCounts;
  end;

implementation

procedure TPresentationTests.SetUp;
begin
  inherited SetUp;
  FCenter := TTyToastCenter.Create;
end;

procedure TPresentationTests.TearDown;
begin
  FCenter.Free;
  FCenter := nil;
  inherited TearDown;
end;

procedure TPresentationTests.ToastsCapAtFiveKeepingNewest;
var
  Index: Integer;
  Listed: TTyToasts;
begin
  for Index := 1 to ToastLimit + 2 do
    FCenter.PostToast('Toast ' + IntToStr(Index), 1000);
  Listed := FCenter.ListToasts;
  AssertEquals('toasts cap at the bound', ToastLimit, Length(Listed));
  AssertEquals('the oldest drops first', 'Toast 3', Listed[0].Text);
  AssertEquals('the newest stays last', 'Toast 7', Listed[High(Listed)].Text);
end;

procedure TPresentationTests.DismissRemovesOneToast;
var
  Listed: TTyToasts;
begin
  FCenter.PostToast('first', 1000);
  FCenter.PostToast('second', 1000);
  FCenter.Dismiss(0);
  Listed := FCenter.ListToasts;
  AssertEquals('one toast is left', 1, Length(Listed));
  AssertEquals('the other one', 'second', Listed[0].Text);
  FCenter.Dismiss(5);
  AssertEquals('an index past the end dismisses nothing', 1,
    Length(FCenter.ListToasts));
end;

procedure TPresentationTests.ExpiryDropsOnlyStaleEntries;
var
  Listed: TTyToasts;
begin
  FCenter.PostToast('Stale toast', 1000);
  FCenter.PostToast('Fresh toast', 4000);
  FCenter.ClearExpired(6000);
  Listed := FCenter.ListToasts;
  AssertEquals('only the fresh toast survives', 1, Length(Listed));
  AssertEquals('the fresh toast stays', 'Fresh toast', Listed[0].Text);
end;

procedure TPresentationTests.ShelfRevealsOnlyOnFailedBuild;
begin
  AssertTrue('a failed build reveals the shelf',
    ShelfRevealForTransition(True));
  AssertFalse('a passing build reveals nothing',
    ShelfRevealForTransition(False));
end;

procedure TPresentationTests.StatusStaysEmptyWhenQuiet;
begin
  AssertEquals('no counts means no suffix', '',
    StatusProjectionText(0, 0));
end;

procedure TPresentationTests.StatusNamesCountsWithSingularForms;
begin
  AssertEquals('singular counts read naturally',
    '  |  1 notification  |  1 operation',
    StatusProjectionText(1, 1));
end;

procedure TPresentationTests.StatusNamesCountsWithPluralForms;
begin
  AssertEquals('plural counts read naturally',
    '  |  2 notifications  |  3 operations',
    StatusProjectionText(2, 3));
end;

procedure TPresentationTests.ProblemsStatusStaysEmptyWhenClean;
begin
  AssertEquals('no problems means no suffix', '',
    ProblemsStatusText(0, 0));
end;

procedure TPresentationTests.ProblemsStatusNamesErrorCounts;
begin
  AssertEquals('a single error reads naturally', '  |  1 error',
    ProblemsStatusText(1, 0));
  AssertEquals('several errors read naturally', '  |  2 errors',
    ProblemsStatusText(2, 0));
end;

procedure TPresentationTests.ProblemsStatusNamesWarningCounts;
begin
  AssertEquals('a single warning reads naturally', '  |  1 warning',
    ProblemsStatusText(0, 1));
  AssertEquals('several warnings read naturally', '  |  3 warnings',
    ProblemsStatusText(0, 3));
end;

procedure TPresentationTests.ProblemsStatusNamesBothCounts;
begin
  AssertEquals('both counts join in error warning order',
    '  |  2 errors  |  1 warning',
    ProblemsStatusText(2, 1));
end;

initialization
  RegisterTest(TPresentationTests);

end.
