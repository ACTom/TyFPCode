unit test_notifications;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, LCLType,
  tyControls.AdvancedListBox, tyControls.Icons.Lucide,
  tyfpcode.app.notifications, tyfpcode.core.listsurface,
  tyfpcode.ui.notifications, tyfpcode.ui.advlistsurface, test_list_support;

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

  TNotificationViewTests = class(TTestCase)
  private
    FCenter: TTyNotificationCenter;
    FSurface: TRecordingListSurface;
    FSurfaceRef: ITyListSurface;
    FView: TTyNotificationView;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ActiveNotificationsComeFirst;
    procedure RepeatsShowTheirCount;
    procedure AcknowledgedRowsAreDimmed;
    procedure KindPicksTheIcon;
  end;

  TAdvancedListBoxSurfaceTests = class(TTestCase)
  private
    FList: TTyAdvancedListBox;
    FActivated: TTyListRowId;
    FSurface: TTyAdvancedListBoxSurface;
    FSurfaceRef: ITyListSurface;
    procedure HandleActivate(ARow: TTyListRowId);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RowsKeepTheirTitleSubtitleAndIcon;
    procedure ADisabledRowKeepsItsIconAndIsDimmed;
    procedure EnterActivatesTheSelectedRow;
    procedure ADoubleClickActivatesTheSelectedRow;
    procedure SelectionMovesAndStaysInRange;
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

procedure TNotificationViewTests.SetUp;
begin
  inherited SetUp;
  FCenter := TTyNotificationCenter.Create;
  FSurface := TRecordingListSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyNotificationView.Create(FSurfaceRef);
end;

procedure TNotificationViewTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
  FCenter.Free;
  FCenter := nil;
  inherited TearDown;
end;

procedure TNotificationViewTests.ActiveNotificationsComeFirst;
var
  FirstId: string;
begin
  FirstId := FCenter.Notify(ntDecision, 'First decision', 'one', 'build');
  FCenter.Acknowledge(FirstId);
  FCenter.Notify(ntAlert, 'Second alert', 'two', 'toolchain');
  FView.Render(FCenter);
  AssertEquals('both notifications list', 2, FSurface.Count);
  AssertEquals('the active row lists first', 'Second alert',
    FSurface.TextOf(0, 0));
  AssertEquals('the detail is the second text', 'two',
    FSurface.TextOf(0, 1));
  AssertEquals('the acknowledged row lists last', 'First decision',
    FSurface.TextOf(1, 0));
end;

procedure TNotificationViewTests.RepeatsShowTheirCount;
begin
  FCenter.Notify(ntBackgroundOutcome, 'Build finished', 'errors: 1', 'build');
  FView.Render(FCenter);
  AssertEquals('a single occurrence shows no count', 'Build finished',
    FSurface.TextOf(0, 0));
  FCenter.Notify(ntBackgroundOutcome, 'Build finished', 'errors: 2', 'build');
  FCenter.Notify(ntBackgroundOutcome, 'Build finished', 'errors: 3', 'build');
  FView.Render(FCenter);
  AssertEquals('repeats coalesce to one row', 1, FSurface.Count);
  AssertEquals('the repeats show their count', 'Build finished (x3)',
    FSurface.TextOf(0, 0));
  AssertEquals('the detail follows the latest', 'errors: 3',
    FSurface.TextOf(0, 1));
end;

procedure TNotificationViewTests.AcknowledgedRowsAreDimmed;
var
  PostedId: string;
begin
  PostedId := FCenter.Notify(ntAlert, 'Toolchain updated', 'fpc', 'toolchain');
  FCenter.Notify(ntDecision, 'Save before build', 'demo.lpi', 'build');
  FCenter.Acknowledge(PostedId);
  FView.Render(FCenter);
  AssertTrue('the active row is enabled', FSurface.EnabledOf(0));
  AssertFalse('the acknowledged row is dimmed', FSurface.EnabledOf(1));
end;

procedure TNotificationViewTests.KindPicksTheIcon;
var
  Kind: TTyNotificationKind;
  Icons: array[TTyNotificationKind] of string;
  Other: TTyNotificationKind;
begin
  for Kind := Low(TTyNotificationKind) to High(TTyNotificationKind) do
    FCenter.Notify(Kind, 'Title ' + IntToStr(Ord(Kind)), '', 'test');
  FView.Render(FCenter);
  AssertEquals('every kind lists', Ord(High(TTyNotificationKind)) + 1,
    FSurface.Count);
  for Kind := Low(TTyNotificationKind) to High(TTyNotificationKind) do
  begin
    Icons[Kind] := FSurface.IconOf(Ord(Kind));
    AssertTrue('the icon is a Lucide glyph: ' + Icons[Kind],
      TyLucideCodepoint(Icons[Kind]) <> 0);
  end;
  for Kind := Low(TTyNotificationKind) to High(TTyNotificationKind) do
    for Other := Low(TTyNotificationKind) to High(TTyNotificationKind) do
      if Other <> Kind then
        AssertTrue('kinds have their own icons: ' + Icons[Kind],
          Icons[Kind] <> Icons[Other]);
end;

procedure TAdvancedListBoxSurfaceTests.SetUp;
begin
  inherited SetUp;
  FActivated := TyNoListRow;
  FList := TTyAdvancedListBox.Create(nil);
  FSurface := TTyAdvancedListBoxSurface.Create(FList);
  FSurfaceRef := FSurface;
  FSurface.OnRowActivate := @HandleActivate;
end;

procedure TAdvancedListBoxSurfaceTests.TearDown;
begin
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  FList.Free;
  FList := nil;
  inherited TearDown;
end;

procedure TAdvancedListBoxSurfaceTests.HandleActivate(ARow: TTyListRowId);
begin
  FActivated := ARow;
end;

procedure TAdvancedListBoxSurfaceTests.RowsKeepTheirTitleSubtitleAndIcon;
var
  Row: TTyListRowId;
begin
  FSurfaceRef.BeginUpdate;
  FSurfaceRef.Clear;
  Row := FSurfaceRef.AddRow(['Build failed', 'errors: 2'], 'circle-alert',
    True);
  FSurfaceRef.AddRow(['Plain'], '', True);
  FSurfaceRef.EndUpdate;
  AssertEquals('the first row has id zero', 0, Row);
  AssertEquals('both rows list', 2, FList.Items.Count);
  AssertEquals('text 0 is the title', 'Build failed', FList.TitleOf(0));
  AssertEquals('text 1 is the subtitle', 'errors: 2', FList.SubtitleOf(0));
  AssertEquals('the icon is named', 'circle-alert', FSurface.IconNameOf(0));
  AssertEquals('a row without a subtitle has none', '', FList.SubtitleOf(1));
  AssertEquals('a row without an icon has none', -1, FList.ImageIndexOf(1));
  AssertTrue('the list draws from the Lucide image list',
    FList.Images is TTyLucideImageList);
end;

procedure TAdvancedListBoxSurfaceTests.ADisabledRowKeepsItsIconAndIsDimmed;
begin
  FSurfaceRef.AddRow(['Seen', 'old'], 'circle-alert', False);
  FSurfaceRef.AddRow(['New', 'fresh'], 'circle-alert', True);
  AssertEquals('a disabled row keeps its own icon', 'circle-alert',
    FSurface.IconNameOf(0));
  AssertFalse('a disabled row is dimmed', FList.ItemEnabled[0]);
  AssertEquals('an enabled row keeps its icon', 'circle-alert',
    FSurface.IconNameOf(1));
  AssertTrue('an enabled row is not dimmed', FList.ItemEnabled[1]);
end;

procedure TAdvancedListBoxSurfaceTests.EnterActivatesTheSelectedRow;
var
  Key: Word;
begin
  FSurfaceRef.AddRow(['One', ''], '', True);
  FSurfaceRef.AddRow(['Two', ''], '', True);
  FSurfaceRef.SelectRow(1);
  Key := VK_RETURN;
  FList.OnKeyDown(FList, Key, []);
  AssertEquals('Enter activates the selected row', 1, FActivated);
  AssertEquals('the key is consumed', 0, Key);
end;

procedure TAdvancedListBoxSurfaceTests.ADoubleClickActivatesTheSelectedRow;
begin
  FSurfaceRef.AddRow(['One', ''], '', True);
  FSurfaceRef.AddRow(['Two', ''], '', True);
  FSurfaceRef.SelectRow(0);
  FList.OnDblClick(FList);
  AssertEquals('a double click activates the selected row', 0, FActivated);
end;

procedure TAdvancedListBoxSurfaceTests.SelectionMovesAndStaysInRange;
begin
  AssertEquals('an empty list selects nothing', TyNoListRow,
    FSurfaceRef.SelectedRow);
  FSurfaceRef.AddRow(['One', ''], '', True);
  FSurfaceRef.AddRow(['Two', ''], '', True);
  FSurfaceRef.MoveSelection(1);
  AssertEquals('the first move selects the first row', 0,
    FSurfaceRef.SelectedRow);
  FSurfaceRef.MoveSelection(5);
  AssertEquals('a move clamps to the last row', 1, FSurfaceRef.SelectedRow);
  FSurfaceRef.MoveSelection(-5);
  AssertEquals('a move clamps to the first row', 0, FSurfaceRef.SelectedRow);
  FSurfaceRef.SelectRow(TyNoListRow);
  AssertEquals('selecting no row clears it', TyNoListRow,
    FSurfaceRef.SelectedRow);
end;

initialization
  RegisterTest(TNotificationCenterTests);
  RegisterTest(TNotificationProducerTests);
  RegisterTest(TNotificationViewTests);
  RegisterTest(TAdvancedListBoxSurfaceTests);

end.
