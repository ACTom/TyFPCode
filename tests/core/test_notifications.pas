unit test_notifications;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.notifications;

type
  TNotificationCenterTests = class(TTestCase)
  private
    FCenter: TTyNotificationCenter;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure PostAssignsStableId;
    procedure RepeatsCoalesceWithOccurrences;
    procedure DistinctKeysListSeparately;
    procedure AcknowledgeRetiresToRecent;
    procedure RepostAfterAcknowledgeOpensNewRow;
    procedure ActiveListsBeforeRecent;
    procedure HistoryCapsAtBound;
  end;

  TNotificationProducerTests = class(TTestCase)
  private
    FCenter: TTyNotificationCenter;
    FProducer: TTyNotificationProducer;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure FailedBuildsCoalesceOnOneRow;
    procedure DistinctContextsListSeparately;
    procedure SuccessfulBuildPostsNothing;
    procedure FailedRunsCoalesceWithOccurrences;
    procedure CleanRunPostsNothing;
    procedure StoppedRunPostsNothing;
  end;

implementation

procedure TNotificationCenterTests.SetUp;
begin
  inherited SetUp;
  FCenter := TTyNotificationCenter.Create;
end;

procedure TNotificationCenterTests.TearDown;
begin
  FCenter.Free;
  FCenter := nil;
  inherited TearDown;
end;

procedure TNotificationCenterTests.PostAssignsStableId;
var
  Found: TTyNotification;
  PostedId: string;
begin
  PostedId := FCenter.Notify(ntDecision, 'Save before build',
    'demo.lpi is dirty', 'build');
  AssertTrue('the posted notification is found',
    FCenter.TryFind(PostedId, Found));
  AssertEquals(Ord(ntDecision), Ord(Found.Kind));
  AssertEquals('Save before build', Found.Title);
  AssertEquals('demo.lpi is dirty', Found.Detail);
  AssertEquals('build', Found.Source);
  AssertEquals('the first post counts once', 1, Found.Occurrences);
end;

procedure TNotificationCenterTests.RepeatsCoalesceWithOccurrences;
var
  FirstId: string;
  Found: TTyNotification;
  Listed: TTyNotifications;
  SecondId: string;
  ThirdId: string;
begin
  FirstId := FCenter.Notify(ntBackgroundOutcome, 'Build finished',
    'errors: 1', 'build');
  SecondId := FCenter.Notify(ntBackgroundOutcome, 'Build finished',
    'errors: 2', 'build');
  ThirdId := FCenter.Notify(ntBackgroundOutcome, 'Build finished',
    'errors: 3', 'build');
  AssertEquals('repeats keep the stable id', FirstId, SecondId);
  AssertEquals('repeats keep the stable id', FirstId, ThirdId);
  Listed := FCenter.ListNotifications;
  AssertEquals('repeats list one row', 1, Length(Listed));
  AssertTrue('the coalesced row is found',
    FCenter.TryFind(FirstId, Found));
  AssertEquals('repeats count three occurrences', 3, Found.Occurrences);
  AssertEquals('the detail refreshes to the latest', 'errors: 3',
    Found.Detail);
end;

procedure TNotificationCenterTests.DistinctKeysListSeparately;
var
  Listed: TTyNotifications;
begin
  FCenter.Notify(ntDecision, 'Save before build', 'demo.lpi', 'build');
  FCenter.Notify(ntAlert, 'Toolchain updated', 'fpc 3.2.2', 'toolchain');
  Listed := FCenter.ListNotifications;
  AssertEquals('distinct keys list separately', 2, Length(Listed));
end;

procedure TNotificationCenterTests.AcknowledgeRetiresToRecent;
var
  Listed: TTyNotifications;
  PostedId: string;
begin
  PostedId := FCenter.Notify(ntDecision, 'Save before build',
    'demo.lpi', 'build');
  FCenter.Acknowledge(PostedId);
  AssertEquals('no active notification remains', 0, FCenter.ActiveCount);
  AssertEquals('one recent notification remains', 1, FCenter.RecentCount);
  Listed := FCenter.ListNotifications;
  AssertEquals('the list carries the one row', 1, Length(Listed));
end;

procedure TNotificationCenterTests.RepostAfterAcknowledgeOpensNewRow;
var
  FirstId: string;
  Found: TTyNotification;
  SecondId: string;
begin
  FirstId := FCenter.Notify(ntAlert, 'Toolchain updated', 'fpc', 'toolchain');
  FCenter.Acknowledge(FirstId);
  SecondId := FCenter.Notify(ntAlert, 'Toolchain updated', 'fpc', 'toolchain');
  AssertTrue('a re-post after acknowledge opens a new row',
    (SecondId <> '') and (SecondId <> FirstId));
  AssertTrue('the new row is active',
    FCenter.TryFind(SecondId, Found));
  AssertEquals('the new row counts once', 1, Found.Occurrences);
  AssertEquals('one active notification remains', 1, FCenter.ActiveCount);
end;

procedure TNotificationCenterTests.ActiveListsBeforeRecent;
var
  FirstId: string;
  Listed: TTyNotifications;
  SecondId: string;
begin
  FirstId := FCenter.Notify(ntDecision, 'First decision', 'one', 'build');
  FCenter.Acknowledge(FirstId);
  SecondId := FCenter.Notify(ntAlert, 'Second alert', 'two', 'toolchain');
  Listed := FCenter.ListNotifications;
  AssertEquals('both rows list', 2, Length(Listed));
  AssertEquals('the active row lists first', SecondId, Listed[0].Id);
  AssertEquals('the recent row lists last', FirstId, Listed[1].Id);
end;

procedure TNotificationCenterTests.HistoryCapsAtBound;
var
  Index: Integer;
  Listed: TTyNotifications;
begin
  for Index := 1 to NotificationHistoryLimit + 5 do
    FCenter.Acknowledge(
      FCenter.Notify(ntAlert, 'Alert ' + IntToStr(Index), 'detail',
        'toolchain'));
  Listed := FCenter.ListNotifications;
  AssertEquals('recent history caps at the bound',
    NotificationHistoryLimit, Length(Listed));
end;

procedure TNotificationProducerTests.SetUp;
begin
  inherited SetUp;
  FCenter := TTyNotificationCenter.Create;
  FProducer := TTyNotificationProducer.Create(FCenter);
end;

procedure TNotificationProducerTests.TearDown;
begin
  FProducer.Free;
  FProducer := nil;
  FCenter.Free;
  FCenter := nil;
  inherited TearDown;
end;

procedure TNotificationProducerTests.FailedBuildsCoalesceOnOneRow;
var
  FirstId: string;
  Found: TTyNotification;
  Listed: TTyNotifications;
  SecondId: string;
begin
  FirstId := FProducer.NoteBuildFinished('demo.lpi', False, 'errors: 1');
  SecondId := FProducer.NoteBuildFinished('demo.lpi', False, 'errors: 2');
  AssertTrue('a failed build posts a row', FirstId <> '');
  AssertEquals('failed repeats keep the stable id', FirstId, SecondId);
  Listed := FCenter.ListNotifications;
  AssertEquals('failed repeats list one row', 1, Length(Listed));
  AssertTrue('the producer row is found',
    FCenter.TryFind(FirstId, Found));
  AssertEquals('failed repeats count two occurrences', 2,
    Found.Occurrences);
  AssertEquals('the detail refreshes to the latest', 'errors: 2',
    Found.Detail);
end;

procedure TNotificationProducerTests.DistinctContextsListSeparately;
var
  Listed: TTyNotifications;
begin
  FProducer.NoteBuildFinished('first.lpi', False, 'errors: 1');
  FProducer.NoteBuildFinished('second.lpi', False, 'errors: 1');
  Listed := FCenter.ListNotifications;
  AssertEquals('distinct contexts list separately', 2, Length(Listed));
end;

procedure TNotificationProducerTests.SuccessfulBuildPostsNothing;
var
  PostedId: string;
begin
  PostedId := FProducer.NoteBuildFinished('demo.lpi', True, 'ok');
  AssertEquals('a successful build posts nothing', '', PostedId);
  AssertEquals('no notification remains', 0, FCenter.ActiveCount);
end;

procedure TNotificationProducerTests.FailedRunsCoalesceWithOccurrences;
var
  FirstId: string;
  Found: TTyNotification;
  Listed: TTyNotifications;
  SecondId: string;
begin
  FirstId := FProducer.NoteRunFinished('demo', 1, False, 'exit code 1');
  SecondId := FProducer.NoteRunFinished('demo', 1, False, 'exit code 1');
  AssertTrue('a failed run posts a row', FirstId <> '');
  AssertEquals('failed repeats keep the stable id', FirstId, SecondId);
  Listed := FCenter.ListNotifications;
  AssertEquals('failed repeats list one row', 1, Length(Listed));
  AssertTrue('the producer row is found',
    FCenter.TryFind(FirstId, Found));
  AssertEquals('failed repeats count two occurrences', 2,
    Found.Occurrences);
end;

procedure TNotificationProducerTests.CleanRunPostsNothing;
var
  PostedId: string;
begin
  PostedId := FProducer.NoteRunFinished('demo', 0, False, 'exit code 0');
  AssertEquals('a clean run posts nothing', '', PostedId);
  AssertEquals('no notification remains', 0, FCenter.ActiveCount);
end;

procedure TNotificationProducerTests.StoppedRunPostsNothing;
var
  PostedId: string;
begin
  PostedId := FProducer.NoteRunFinished('demo', 1, True, 'stopped');
  AssertEquals('a stopped run posts nothing', '', PostedId);
  AssertEquals('no notification remains', 0, FCenter.ActiveCount);
end;

initialization
  RegisterTest(TNotificationCenterTests);
  RegisterTest(TNotificationProducerTests);

end.
