unit test_mainform_notifications;

{$mode objfpc}{$H+}

interface

uses
  tyControls.ListBox,
  Classes, SysUtils, Controls, StdCtrls, fpcunit, testregistry,
  tyControls.ToolWindows,
  tyfpcode.app.controller, tyfpcode.app.notifications,
  tyfpcode.app.operations, tyfpcode.app.presentation,
  tyfpcode.core.settings, tyfpcode.mainform, tyControls.Notification,
  tyControls.Alert, test_support;

type
  TTyControlAccess = class(TControl);

  TMainFormNotificationsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheOverlayListsThePostedNotification;
    procedure InvokingAcknowledgesThroughTheButton;
    procedure DismissingKeepsTheNotificationAlive;
    procedure FailedBuildTransitionFinishesAndNotifiesOnce;
    procedure SuccessfulBuildTransitionStaysQuiet;
    procedure RepeatedBuildFailuresCoalesce;
    procedure TransitionWithNoOpenOperationPostsNothing;
    procedure FailedRunTransitionNotifiesOnce;
    procedure CleanRunTransitionStaysQuiet;
    procedure StoppedRunTransitionStaysQuiet;
    procedure StoppedBuildTransitionStaysQuiet;
    procedure SuccessfulBuildTransitionToastsOnceWithoutReveal;
    procedure StoppedRunTransitionToastsOnceWithoutRow;
    procedure FailedBuildTransitionRevealsOutputWithoutFocusAndPostsNoToast;
    procedure StatusSuffixNamesCountsAfterFailureAndMatchesControllerWhenQuiet;
    procedure AToastIsACornerCardThatClosesItself;
    procedure AClosedToastIsReleasedOnTheNextTick;
  end;

implementation

procedure TMainFormNotificationsTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormNotificationsTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormNotificationsTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FRoot := CreateTestDirectory('tyfpcode-notifications-');
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormNotificationsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
  StateDirectory: string;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  RestoreUserSettings;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the notifications temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormNotificationsTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

procedure TMainFormNotificationsTests.TheOverlayListsThePostedNotification;
var
  List: TTyListBox;
begin
  FForm.PostNotificationForTest(ntDecision, 'Save before build',
    'demo.lpi', 'build');
  FForm.PostNotificationForTest(ntDecision, 'Save before build',
    'demo.lpi', 'build');
  FForm.OpenNotifications;
  List := ChildNamed('NotificationsList') as TTyListBox;
  AssertEquals('the repeats coalesce to one row', 1, List.Items.Count);
  AssertTrue('the kind lists',
    Pos('Decision', List.Items.Text) > 0);
  AssertTrue('the coalesced count lists',
    Pos('x2', List.Items.Text) > 0);
  AssertTrue('the overlay is visible',
    ChildNamed('NotificationsHost').Visible);
end;

procedure TMainFormNotificationsTests.InvokingAcknowledgesThroughTheButton;
var
  List: TTyListBox;
begin
  FForm.PostNotificationForTest(ntAlert, 'Toolchain updated',
    'fpc 3.2.2', 'toolchain');
  FForm.OpenNotifications;
  List := ChildNamed('NotificationsList') as TTyListBox;
  AssertEquals('the posted notification lists', 1, List.Items.Count);
  List.ItemIndex := 0;
  FForm.InvokeNotificationsForTest;
  AssertEquals('invoking acknowledges the row', 0,
    FForm.Notifications.ActiveCount);
  AssertEquals('the row retires to recent', 1,
    FForm.Notifications.RecentCount);
  AssertTrue('the overlay dismisses after invoke',
    not ChildNamed('NotificationsHost').Visible);
end;

procedure TMainFormNotificationsTests.DismissingKeepsTheNotificationAlive;
begin
  FForm.PostNotificationForTest(ntBackgroundOutcome, 'Build finished',
    'errors: 1', 'build');
  FForm.OpenNotifications;
  FForm.CloseNotifications;
  AssertFalse('the overlay dismisses',
    ChildNamed('NotificationsHost').Visible);
  AssertEquals('the notification survives the dismiss', 1,
    FForm.Notifications.ActiveCount);
end;

procedure TMainFormNotificationsTests.FailedBuildTransitionFinishesAndNotifiesOnce;
var
  Finished: TTyOperation;
  Listed: TTyNotifications;
  OperationId: string;
begin
  OperationId := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  AssertTrue('the finished build operation is found',
    FForm.Operations.TryFind(OperationId, Finished));
  AssertEquals('the failed build finishes Failed',
    Ord(opsFailed), Ord(Finished.State));
  AssertEquals('the failed build posts one notification', 1,
    FForm.Notifications.ActiveCount);
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  Listed := FForm.Notifications.ListNotifications;
  AssertEquals('the cleared trigger never double-posts', 1, Length(Listed));
  AssertEquals('the cleared trigger never bumps occurrences', 1,
    Listed[0].Occurrences);
end;

procedure TMainFormNotificationsTests.SuccessfulBuildTransitionStaysQuiet;
var
  Finished: TTyOperation;
  OperationId: string;
begin
  OperationId := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  AssertTrue('the finished build operation is found',
    FForm.Operations.TryFind(OperationId, Finished));
  AssertEquals('the successful build finishes Succeeded',
    Ord(opsSucceeded), Ord(Finished.State));
  AssertEquals('the successful build posts nothing', 0,
    FForm.Notifications.ActiveCount);
end;

procedure TMainFormNotificationsTests.RepeatedBuildFailuresCoalesce;
var
  Listed: TTyNotifications;
begin
  FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  Listed := FForm.Notifications.ListNotifications;
  AssertEquals('repeated failures coalesce to one row', 1, Length(Listed));
  AssertEquals('repeated failures count two occurrences', 2,
    Listed[0].Occurrences);
end;

procedure TMainFormNotificationsTests.TransitionWithNoOpenOperationPostsNothing;
begin
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  AssertEquals('a transition with no open operation posts nothing', 0,
    FForm.Notifications.ActiveCount);
end;

procedure TMainFormNotificationsTests.FailedRunTransitionNotifiesOnce;
var
  Finished: TTyOperation;
  Listed: TTyNotifications;
  OperationId: string;
begin
  OperationId := FForm.StageRunOperationForTest('demo');
  FForm.NoteControllerTransition(aosRunning, aosIdle, True, 1, False);
  AssertTrue('the finished run operation is found',
    FForm.Operations.TryFind(OperationId, Finished));
  AssertEquals('the failed run finishes Failed',
    Ord(opsFailed), Ord(Finished.State));
  Listed := FForm.Notifications.ListNotifications;
  AssertEquals('the failed run posts one notification', 1, Length(Listed));
  AssertEquals('the failed run posts through the run source', 'run',
    Listed[0].Source);
end;

procedure TMainFormNotificationsTests.CleanRunTransitionStaysQuiet;
var
  Finished: TTyOperation;
  OperationId: string;
begin
  OperationId := FForm.StageRunOperationForTest('demo');
  FForm.NoteControllerTransition(aosRunning, aosIdle, True, 0, False);
  AssertTrue('the finished run operation is found',
    FForm.Operations.TryFind(OperationId, Finished));
  AssertEquals('the clean run finishes Succeeded',
    Ord(opsSucceeded), Ord(Finished.State));
  AssertEquals('the clean run posts nothing', 0,
    FForm.Notifications.ActiveCount);
end;

procedure TMainFormNotificationsTests.StoppedRunTransitionStaysQuiet;
var
  Finished: TTyOperation;
  OperationId: string;
begin
  OperationId := FForm.StageRunOperationForTest('demo');
  FForm.NoteControllerTransition(aosStopping, aosIdle, False, 1, True);
  AssertTrue('the finished run operation is found',
    FForm.Operations.TryFind(OperationId, Finished));
  AssertEquals('the stopped run finishes Cancelled',
    Ord(opsCancelled), Ord(Finished.State));
  AssertEquals('the stopped run posts nothing', 0,
    FForm.Notifications.ActiveCount);
end;

procedure TMainFormNotificationsTests.StoppedBuildTransitionStaysQuiet;
var
  Finished: TTyOperation;
  OperationId: string;
begin
  OperationId := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosStopping, aosIdle, False, 1, True);
  AssertTrue('the finished build operation is found',
    FForm.Operations.TryFind(OperationId, Finished));
  AssertEquals('the stopped build finishes Cancelled',
    Ord(opsCancelled), Ord(Finished.State));
  AssertEquals('the stopped build posts nothing', 0,
    FForm.Notifications.ActiveCount);
end;

procedure TMainFormNotificationsTests.AToastIsACornerCardThatClosesItself;
var
  Card: TTyNotification;
begin
  FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  AssertEquals('the build toasts one card', 1, FForm.ToastCardCount);
  Card := FForm.ToastCards[0];
  AssertTrue('it times out by itself', Card.Duration > 0);
  AssertTrue('and can be closed early', Card.Closable);
  AssertTrue('in the bottom right corner', Card.Position = npBottomRight);
end;

procedure TMainFormNotificationsTests.AClosedToastIsReleasedOnTheNextTick;
var
  Card: TTyNotification;
begin
  FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  Card := FForm.ToastCards[0];
  AssertTrue('the form hears the card close', Assigned(Card.OnClose));
  Card.OnClose(Card);
  AssertEquals('nothing is freed inside the close', 1, FForm.ToastCardCount);
  FForm.Poll;
  AssertEquals('the poll tick releases it', 0, FForm.ToastCardCount);
end;

procedure TMainFormNotificationsTests.SuccessfulBuildTransitionToastsOnceWithoutReveal;
var
  ActiveBefore: TControl;
  OperationId: string;
begin
  FForm.StageShelfForTest('terminal', True);
  ActiveBefore := FForm.ActiveControl;
  OperationId := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  AssertEquals('the successful build posts no notification', 0,
    FForm.Notifications.ActiveCount);
  AssertEquals('the successful build toasts once', 1,
    Length(FForm.Toasts.ListToasts));
  AssertEquals('the toast is one card', 1, FForm.ToastCardCount);
  AssertTrue('the card names the context',
    Pos('demo.lpi', FForm.ToastCards[0].Message) > 0);
  AssertTrue('as a success', FForm.ToastCards[0].NotificationType = atSuccess);
  AssertEquals('the successful build leaves the shelf page', 'terminal',
    FForm.ShelfPageForTest);
  AssertTrue('the successful build leaves the shelf collapsed',
    FForm.ShelfCollapsedForTest);
  AssertTrue('the successful build never moves focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormNotificationsTests.StoppedRunTransitionToastsOnceWithoutRow;
var
  Finished: TTyOperation;
  OperationId: string;
begin
  OperationId := FForm.StageRunOperationForTest('demo');
  FForm.NoteControllerTransition(aosStopping, aosIdle, False, 1, True);
  AssertTrue('the finished run operation is found',
    FForm.Operations.TryFind(OperationId, Finished));
  AssertEquals('the stopped run finishes Cancelled',
    Ord(opsCancelled), Ord(Finished.State));
  AssertEquals('the stopped run posts no notification', 0,
    FForm.Notifications.ActiveCount);
  AssertEquals('the stopped run toasts once', 1,
    Length(FForm.Toasts.ListToasts));
  AssertEquals('the toast is one card', 1, FForm.ToastCardCount);
  AssertTrue('the card names the context',
    Pos('demo', FForm.ToastCards[0].Message) > 0);
end;

procedure TMainFormNotificationsTests.FailedBuildTransitionRevealsOutputWithoutFocusAndPostsNoToast;
var
  ActiveBefore: TControl;
  OperationId: string;
begin
  FForm.StageShelfForTest('terminal', True);
  ActiveBefore := FForm.ActiveControl;
  OperationId := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  AssertEquals('the failed build posts one notification', 1,
    FForm.Notifications.ActiveCount);
  AssertEquals('the failed build posts no toast', 0,
    Length(FForm.Toasts.ListToasts));
  AssertEquals('and shows no card', 0, FForm.ToastCardCount);
  AssertEquals('the failed build selects the output page', 'output',
    FForm.ShelfPageForTest);
  AssertFalse('the failed build expands the shelf',
    FForm.ShelfCollapsedForTest);
  AssertNull('OutputHost is gone', FForm.FindComponent('OutputHost'));
  AssertTrue('the failed build selects the output window',
    (ChildNamed('BottomBar') as TTyToolWindowBar).ActiveWindow =
      (ChildNamed('OutputWin') as TTyToolWindow));
  AssertTrue('the reveal never moves focus',
    FForm.ActiveControl = ActiveBefore);
end;

procedure TMainFormNotificationsTests.StatusSuffixNamesCountsAfterFailureAndMatchesControllerWhenQuiet;
var
  OperationId: string;
begin
  AssertEquals('a quiet window shows no activity item', '',
    FForm.StatusItemText(siOperations));
  OperationId := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  AssertTrue('the activity item names the notification: ' +
    FForm.StatusItemText(siOperations),
    Pos('1 notification', FForm.StatusItemText(siOperations)) > 0);
  AssertTrue('and the status bar shows it: ' + FForm.StatusTextForTest,
    Pos('1 notification', FForm.StatusTextForTest) > 0);
  AssertTrue('the toolchain item stays beside it',
    Pos(FForm.StatusItemText(siToolchain), FForm.StatusTextForTest) > 0);
end;

initialization
  RegisterTest(TMainFormNotificationsTests);

end.
