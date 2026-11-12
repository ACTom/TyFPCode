unit test_mainform_notifications;

{$mode objfpc}{$H+}

interface

uses
  Windows, tyControls.AdvancedListBox, tyControls.StatusBar,
  Classes, SysUtils, Controls, Forms, StdCtrls, LCLType, fpcunit, testregistry,
  tyControls.ToolWindows, tyfpcode.ui.notificationsframe,
  tyfpcode.app.controller, tyfpcode.app.notifications,
  tyfpcode.app.operations, tyfpcode.app.presentation,
  tyfpcode.core.settings, tyfpcode.core.journal, tyfpcode.core.documentstore,
  tyfpcode.core.workspace, tyfpcode.app.editortabs, tyControls.HtmlLabel,
  tyfpcode.mainform, tyControls.Notification,
  tyControls.Alert, test_support, test_controller;

type
  TTyControlAccess = class(TControl);

  TMainFormNotificationsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    FLastClickTick: QWord;
    function ChildNamed(const AName: string): TControl;
    function Frame: TTyNotificationsFrame;
    function WriteOrphan(const AName, AText: string): string;
    function RecoveryHtml: string;
    function WelcomeIsActive: Boolean;
    procedure ClickTheBell;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheBellOpensTheNotificationList;
    procedure InvokingARowAcknowledgesIt;
    procedure ClearAcknowledgesEveryActiveRow;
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
    procedure InvokingTheRecoveryNotificationShowsWelcome;
    procedure ARecoveryNotificationPostedUnderAnOpenListAppearsInIt;
    procedure RecoverAndDiscardEachActOnOneDocument;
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

function TMainFormNotificationsTests.Frame: TTyNotificationsFrame;
begin
  Result := ChildNamed('NotificationsFrame') as TTyNotificationsFrame;
end;

procedure TMainFormNotificationsTests.ClickTheBell;
var
  Bar: TTyStatusBar;
  Cell: TRect;
  Since: QWord;
  Where: LPARAM;
begin
  FForm.Poll;
  Bar := ChildNamed('StatusBarControl') as TTyStatusBar;
  Bar.Width := Bar.Parent.ClientWidth;
  Cell := Bar.PanelRect(Bar.Panels.Count - 1);
  AssertFalse('the bell panel has a cell', IsRectEmpty(Cell));
  Since := GetTickCount64 - FLastClickTick;
  if Since <= 2 * GetDoubleClickTime then
    Sleep(2 * GetDoubleClickTime - Since);
  Where := LPARAM(((Bar.Height div 2) shl 16) or
    (((Cell.Left + Cell.Right) div 2) and $FFFF));
  Windows.SendMessage(Bar.Handle, WM_LBUTTONDOWN, MK_LBUTTON, Where);
  Windows.SendMessage(Bar.Handle, WM_LBUTTONUP, 0, Where);
  FLastClickTick := GetTickCount64;
end;

procedure TMainFormNotificationsTests.TheBellOpensTheNotificationList;
var
  Details, Titles: TStringArray;
begin
  FForm.PostNotificationForTest(ntDecision, 'Save before build',
    'demo.lpi', 'build');
  FForm.PostNotificationForTest(ntDecision, 'Save before build',
    'demo.lpi', 'build');
  AssertFalse('the list starts closed', FForm.NotificationsShowing);
  ClickTheBell;
  AssertTrue('a click on the bell opens the list', FForm.NotificationsShowing);
  Titles := FForm.NotificationTitlesForTest;
  Details := FForm.NotificationDetailsForTest;
  AssertEquals('the repeats coalesce to one row', 1, Length(Titles));
  AssertEquals('the title lists with its count', 'Save before build (x2)',
    Titles[0]);
  AssertEquals('the detail lists', 'demo.lpi', Details[0]);
  AssertTrue('the list is a TyControls advanced list box',
    Frame.NotificationsList is TTyAdvancedListBox);
  AssertTrue('it is a window of its own',
    GetParentForm(Frame.NotificationsList) <> FForm);
  ClickTheBell;
  AssertFalse('a second click closes it', FForm.NotificationsShowing);
  AssertEquals('closing keeps the notification', 1,
    FForm.Notifications.ActiveCount);
end;

procedure TMainFormNotificationsTests.InvokingARowAcknowledgesIt;
var
  Icons: TStringArray;
  Key: Word;
begin
  FForm.PostNotificationForTest(ntAlert, 'Toolchain updated',
    'fpc 3.2.2', 'toolchain');
  FForm.OpenNotifications;
  AssertEquals('the posted notification lists', 1,
    Length(FForm.NotificationTitlesForTest));
  Frame.NotificationsList.ItemIndex := 0;
  Key := VK_RETURN;
  Frame.NotificationsList.OnKeyDown(Frame.NotificationsList, Key, []);
  AssertEquals('invoking acknowledges the row', 0,
    FForm.Notifications.ActiveCount);
  AssertEquals('the row retires to recent', 1,
    FForm.Notifications.RecentCount);
  AssertTrue('the list stays open', FForm.NotificationsShowing);
  Icons := FForm.NotificationIconsForTest;
  AssertEquals('the acknowledged row stays listed', 1, Length(Icons));
  AssertEquals('and keeps its own icon', 'circle-alert', Icons[0]);
  AssertFalse('and is dimmed', Frame.NotificationsList.ItemEnabled[0]);
end;

procedure TMainFormNotificationsTests.ClearAcknowledgesEveryActiveRow;
begin
  FForm.PostNotificationForTest(ntAlert, 'Toolchain updated', 'fpc', 'a');
  FForm.PostNotificationForTest(ntDecision, 'Save before build', 'demo', 'b');
  FForm.PostNotificationForTest(ntDataLossRisk, 'Unsaved work', 'a.pas', 'c');
  FForm.OpenNotifications;
  AssertEquals('three rows list', 3, Length(FForm.NotificationTitlesForTest));
  Frame.ClearButton.Click;
  AssertEquals('clear acknowledges every active row', 0,
    FForm.Notifications.ActiveCount);
  AssertEquals('all three retire to recent', 3,
    FForm.Notifications.RecentCount);
  AssertEquals('they stay listed', 3, Length(FForm.NotificationTitlesForTest));
  AssertTrue('the list stays open', FForm.NotificationsShowing);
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
  Bar: TTyStatusBar;
  OperationId: string;
begin
  Bar := ChildNamed('StatusBarControl') as TTyStatusBar;
  AssertEquals('a quiet window shows no activity item', '',
    FForm.StatusItemText(siOperations));
  AssertEquals('a quiet bell shows no count', '',
    FForm.StatusItemText(siNotifications));
  AssertEquals('a quiet bell is a bell', 'bell', FForm.BellIconForTest);
  OperationId := FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, False, 1, False);
  AssertEquals('the bell counts the notification', '1',
    FForm.StatusItemText(siNotifications));
  AssertEquals('an active notification makes it a dotted bell', 'bell-dot',
    FForm.BellIconForTest);
  AssertEquals('the bell is the rightmost panel and shows the count', '1',
    Bar.Panels[Bar.Panels.Count - 1].Text);
  AssertEquals('the count has left the activity item', '',
    FForm.StatusItemText(siOperations));
  AssertTrue('the toolchain item stays beside it',
    Pos(FForm.StatusItemText(siToolchain), FForm.StatusTextForTest) > 0);
end;

function TMainFormNotificationsTests.WriteOrphan(const AName,
  AText: string): string;
var
  Journal: TTyJournal;
  Store: TTyDocumentStore;
  Workspace: TTyWorkspace;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString('unit ' + AName + ';'));
  Workspace := TTyWorkspace.Create;
  Store := TTyDocumentStore.Create;
  try
    AssertTrue('the workspace opens for the file',
      Workspace.OpenForFile(Result));
    Journal := TTyJournal.Create(Workspace.StateDirectory);
    try
      Store.Open(Result);
      Store[0].ReplaceText(UnicodeString(AText));
      Journal.NoteDocument(Store[0]);
      Journal.Flush(GetTickCount64 + JournalDebounceMs + 1);
    finally
      Journal.Free;
    end;
  finally
    Store.Free;
    Workspace.Free;
  end;
end;

function TMainFormNotificationsTests.RecoveryHtml: string;
begin
  Result := (FForm.WelcomeFrame.FindComponent('RecoveryLabel') as
    TTyHtmlLabel).Html;
end;

function TMainFormNotificationsTests.WelcomeIsActive: Boolean;
begin
  Result := (FForm.EditorTabs.Active >= 0) and
    (FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkWelcome);
end;

procedure TMainFormNotificationsTests.
  InvokingTheRecoveryNotificationShowsWelcome;
var
  Key: Word;
  Path: string;
begin
  Path := WriteOrphan('first.pas', 'unit first; { unsaved }');
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  FForm.ActivateTab(FForm.EditorTabs.IndexOfPath(Path));
  AssertFalse('the file tab is in front', WelcomeIsActive);
  FForm.OpenNotifications;
  AssertEquals('the recovery notification lists', 1,
    Length(FForm.NotificationTitlesForTest));
  AssertEquals('under its title', 'Unsaved work can be recovered',
    FForm.NotificationTitlesForTest[0]);
  Frame.NotificationsList.ItemIndex := 0;
  Key := VK_RETURN;
  Frame.NotificationsList.OnKeyDown(Frame.NotificationsList, Key, []);
  AssertTrue('the list is not closed inside its own event',
    FForm.NotificationsShowing);
  FForm.Poll;
  AssertTrue('invoking it shows Welcome', WelcomeIsActive);
  AssertFalse('and the list has closed', FForm.NotificationsShowing);
  AssertTrue('the work is still on offer there',
    Pos('tyfpcode:recover/0', RecoveryHtml) > 0);
end;

procedure TMainFormNotificationsTests.
  ARecoveryNotificationPostedUnderAnOpenListAppearsInIt;
var
  Path: string;
begin
  Path := WriteOrphan('first.pas', 'unit first; { unsaved }');
  FForm.PostNotificationForTest(ntAlert, 'Toolchain updated', 'fpc', 'a');
  FForm.OpenNotifications;
  AssertEquals('one row lists before the work is found', 1,
    Length(FForm.NotificationTitlesForTest));
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertTrue('the list stays open', FForm.NotificationsShowing);
  AssertEquals('the open list shows the new row without reopening', 2,
    Length(FForm.NotificationTitlesForTest));
  AssertEquals('it is the recovery one', 'Unsaved work can be recovered',
    FForm.NotificationTitlesForTest[1]);
end;

procedure TMainFormNotificationsTests.RecoverAndDiscardEachActOnOneDocument;
var
  Dialogs: TFakeAppDialogs;
  First, Second, Later, Earlier: string;
  StateDirectory: string;
begin
  First := WriteOrphan('first.pas', 'unit first; { unsaved }');
  Second := WriteOrphan('second.pas', 'unit second; { unsaved }');
  AssertTrue('the file opens', FForm.OpenDocument(First));
  Dialogs := TFakeAppDialogs.Create;
  Dialogs.ConfirmAnswer := True;
  FForm.SetDialogsForTest(Dialogs);
  StateDirectory := FForm.Workspace.StateDirectory;
  AssertEquals('two documents are on offer', 2,
    Length(TTyJournalScan.Scan(StateDirectory)));
  AssertTrue('both are named in Welcome',
    (Pos('first.pas', RecoveryHtml) > 0) and
    (Pos('second.pas', RecoveryHtml) > 0));
  if Pos('first.pas', RecoveryHtml) < Pos('second.pas', RecoveryHtml) then
  begin
    Earlier := 'first.pas';
    Later := 'second.pas';
  end
  else
  begin
    Earlier := 'second.pas';
    Later := 'first.pas';
  end;
  FForm.WelcomeFrame.ClickLinkForTest('tyfpcode:discard-recovery/1');
  FForm.Poll;
  AssertEquals('discarding one leaves the other journal', 1,
    Length(TTyJournalScan.Scan(StateDirectory)));
  AssertEquals('the one linked second is gone', 0, Pos(Later, RecoveryHtml));
  AssertTrue('and the one listed first is still on offer',
    Pos(Earlier, RecoveryHtml) > 0);
  AssertTrue('under the first link',
    Pos('tyfpcode:recover/0', RecoveryHtml) > 0);
  AssertEquals('only one is named now', 0,
    Pos('tyfpcode:recover/1', RecoveryHtml));
  AssertTrue('the notification is still active',
    FForm.Notifications.ActiveCount > 0);
  FForm.WelcomeFrame.ClickLinkForTest('tyfpcode:recover/0');
  FForm.Poll;
  AssertEquals('recovering the last one clears the offer', '', RecoveryHtml);
  AssertEquals('and the journal', 0,
    Length(TTyJournalScan.Scan(StateDirectory)));
  AssertEquals('and retires the notification', 0,
    FForm.Notifications.ActiveCount);
  AssertFalse('Welcome gives way to the recovered document', WelcomeIsActive);
end;

initialization
  RegisterTest(TMainFormNotificationsTests);

end.
