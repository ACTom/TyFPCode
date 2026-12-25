unit test_mainform_overlays;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.app.preferences, tyfpcode.core.options,
  Windows, Classes, SysUtils, Controls, ExtCtrls, Forms, fpcunit,
  testregistry,
  ATSynEdit, ATSynEdit_Commands, LCLType, tyControls.Types, tyControls.Base,
  tyControls.ListView, tyControls.Edit, tyControls.StatusBar,
  tyControls.ActivityIndicator, tyControls.ToolWindows, tyControls.Popover,
  tyControls.TyLabel, tyControls.TreeView, tyControls.GlyphButtons,
  tyControls.Memo, tyControls.AdvancedListBox, tyfpcode.ui.notificationsframe,
  tyfpcode.ui.changebarframe, tyfpcode.app.externalchange, tyControls.Alert,
  tyControls.Button, tyControls.TabSet, tyControls.Terminal,
  tyControls.Notification,
  tyfpcode.app.controller, tyfpcode.app.operations, tyfpcode.app.notifications, tyfpcode.ui.layout,
  tyfpcode.app.quickpick, tyfpcode.core.process,
  tyfpcode.core.settings, tyfpcode.lang.protocol, tyfpcode.mainform, tyfpcode.app.commands,
  test_support, test_mainform_support, test_controller;

type
  TMainFormOverlaysTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FDialogs: TFakeAppDialogs;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    FLastClickTick: QWord;
    FCursorMoved: Boolean;
    FCursorBefore: TPoint;
    FDataSink: RawByteString;
    function Child(const AName: string): TComponent;
    function ToastWindow: TCustomForm;
    function Editor: TATSynEdit;
    function TypedLineText: string;
    procedure CollectData(Sender: TObject; const AData: RawByteString);
    procedure FocusTerminal;
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure Type_(const AText: string);
    procedure OpenUnitWithPrefix(const APrefix: string);
    procedure Answer;
    procedure OpenCompletion(const APrefix: string);
    function CompletionFrame: TControl;
    function QueryEdit: TTyEdit;
    procedure SendKeyTo(AControl: TWinControl; AKey: Word);
    procedure SendChordTo(AControl: TWinControl; AKey: Word;
      AShift: TShiftState);
    procedure ClickAt(AControl: TWinControl; X, Y: Integer);
    procedure PointAt(AControl: TControl; X, Y: Integer);
    procedure RestoreCursor;
    procedure TakeActivationAway;
    function QuickPickWindow: TCustomForm;
    function QueryHoldsTheFocus: Boolean;
    procedure TypeInto(AControl: TWinControl; const AText: string);
    procedure OpenPlainUnit;
    function StatusPanelOf(const AText: string): Integer;
    procedure ClickStatusPanel(const AText: string);
    procedure OpenBuildModes;
    function OpenGroupCopy: string;
    function PanelX(const AText: string): Integer;
    procedure OpenRenameUnit;
    function RenamePopover: TTyPopover;
    function NameEdit: TTyEdit;
    function StatusLabel: TTyLabel;
    function RenameWindow: TCustomForm;
    function RenamedLine: string;
    procedure RenameTo(const AName: string; AShift: TShiftState);
    procedure StageRename(ACorrelation: Int64);
    procedure AnswerRename(ACorrelation: Int64);
    procedure OpenRefactorPreview;
    function NotificationsWindow: TCustomForm;
    function BellPanelIndex: Integer;
    function BellX: Integer;
    function IndicatorX: Integer;
    function ChangeBar: TTyChangeBarFrame;
    function OpenChangeUnit(const AName, AText: string): string;
    procedure WriteBehind(const APath, AText: string);
    procedure ClickAndPoll(AAction: TTyAlertAction);
    function CommandDetail(const AId: string): string;
    function CommandTitle(const AId: string): string;
    procedure RunCommand(const AId: string);
    procedure ShowForm;
    procedure DoubleClickAt(AControl: TWinControl; X, Y: Integer);
    function SearchBox: TWinControl;
    function ShowTerminalBesideAUnit: TWinControl;
    function ShowSearchBesideAUnit: TWinControl;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure CompletionIsAListViewBesideTheCaret;
    procedure TypingNarrowsTheCompletion;
    procedure EnterInsertsTheSelectedItem;
    procedure EscapeClosesAndKeepsTheText;
    procedure TheEditorKeepsFocusWhileTheListIsOpen;
    procedure ADoubleClickedRowInsertsAndRefocusesTheEditor;
    procedure NearTheBottomTheListOpensAboveTheCaret;
    procedure UpAndDownMoveTheSelection;
    procedure AnAnswerAfterMoreLettersIsNarrowed;
    procedure AnAnswerAfterEscapeShowsNothing;
    procedure AnAnswerForAnotherDocumentShowsNothing;
    procedure CtrlSpaceInTheSearchBoxIsLeftToIt;
    procedure LeavingTheLineClosesTheList;
    procedure AnotherCharacterClosesTheList;
    procedure TypingPastTheLastMatchClosesTheList;
    procedure TheCommandCenterDropsFromTheTitleBar;
    procedure DownMovesTheSelectionFromTheQuery;
    procedure EnterRunsTheSelectedCommand;
    procedure AChosenCommandDoesNotWaitForTheTick;
    procedure ThePopoversKeepTheirWindowsBetweenShows;
    procedure ThePopoversScaleWithTheWindow;
    procedure CtrlPOpensQuickOpen;
    procedure EscapeReturnsFocusToTheEditor;
    procedure EscapeFromTheQuickPickReturnsToTheTerminal;
    procedure EscapeFromTheQuickPickReturnsToTheSearchBox;
    procedure AClickOutsideTheQuickPickKeepsTheFocusItMoved;
    procedure CtrlShiftPInTheQuickPickClosesIt;
    procedure TheTitleBoxClosesAnOpenQuickPick;
    procedure ThePollTickLeavesItOpen;
    procedure AToastShowsWhileTheQuickPickStaysOpen;
    procedure AToastStaysInsideTheWindow;
    procedure NoOverlayPanelsRemain;
    procedure AClickOnTheTitleBoxThatClosesItDoesNotReopenIt;
    procedure AClickOnARowKeepsTypingInTheQuery;
    procedure ClickingTheBuildContextOpensItsList;
    procedure ChoosingAModeFromTheListSwitchesIt;
    procedure ChoosingATargetFromTheListSetsIt;
    procedure ChoosingAProjectFromTheListActivatesIt;
    procedure ClickingProblemsShowsTheProblemsPanel;
    procedure ClickingTheBranchShowsSourceControl;
    procedure ClickingTheLaunchItemOpensItsList;
    procedure ClickingTheToolchainOpensItsList;
    procedure TheIndicatorSpinsOnlyWhileAnOperationRuns;
    procedure TheProjectsWindowHasNoSelectors;
    procedure EveryStatusListHasACommand;
    procedure RunActiveProfileNeedsAnActiveProfile;
    procedure AStatusPressThatClosesItsListDoesNotReopenIt;
    procedure AStatusPressClosesTheListItsCommandOpened;
    procedure AClickOnTheIndicatorThatClosesTheListDoesNotReopenIt;
    procedure AClickOnTheSpinnerIsAClickOnItsItem;
    procedure TheCutOperationsTextLeavesTheSpinnerItsRoom;
    procedure AQuickSecondPressOnTheSpinnerCountsLikeOneOnTheText;
    procedure F2OpensTheRenameBoxAtTheIdentifier;
    procedure EnterAppliesARenameThatNeedsNoReview;
    procedure AnAppliedRenameKeepsTheCaret;
    procedure ShiftEnterOpensRefactorPreview;
    procedure ApplyFromThePreviewCommitsAndClosesIt;
    procedure ARefusedRenameKeepsTheBoxWithItsReason;
    procedure EscapeCancelsTheRename;
    procedure NoRenameWindowOrMemoRemains;
    procedure ARefactorPreviewStaysOutOfTheStoredLayout;
    procedure ARefusedApplyReportsAndClosesThePreview;
    procedure ASpanInAMissingFileShowsNoLineAndLeadsNowhere;
    procedure ARefusalWithoutAReasonStillSaysSo;
    procedure ARefusedCommitKeepsTheBoxWithItsReason;
    procedure EnterWithAnUnchangedNameClosesTheBox;
    procedure TheBellShowsTheActiveCount;
    procedure NoNotificationsHostRemains;
    procedure AClickOnTheBellThatClosesTheListDoesNotReopenIt;
    procedure TheBellAndTheIndicatorLandOnTheirOwnPanels;
    procedure ShowNotificationsIsACommand;
    procedure EscapeFromTheBellListReturnsToTheTerminal;
    procedure EscapeFromTheBellListReturnsToTheSearchBox;
    procedure TheBarAppearsAboveTheEditor;
    procedure ReloadFromTheBarLoadsTheDiskText;
    procedure AClickOnTheBarsReloadReloads;
    procedure ReloadFromTheBarKeepsTheCaretAndTheTopLine;
    procedure TheBarFollowsTheActiveTab;
    procedure CtrlShiftPInTheTerminalOpensTheCommandCenter;
    procedure CtrlBInTheTerminalTogglesTheSideBar;
    procedure CtrlCInTheTerminalGoesToTheShell;
    procedure TheTerminalPassesTheWorkbenchChordsToTheForm;
    procedure CtrlSpaceAndCtrlJInTheTerminalReachTheShell;
    procedure ThePassedChordIsNotSwallowedWithoutTheKeyPreview;
    procedure TheTerminalKeepsEditorOnlyKeysForTheShell;
    procedure CtrlTabInTheTerminalSwitchesTheEditorTab;
    procedure NoReconcileMemoRemains;
    procedure AMergeableChangeOffersMerge;
    procedure MergeIsDrawnAsTheRecommendedAction;
    procedure AConflictOffersNoMergeAndNamesTheLine;
    procedure ADeletedFileOffersOnlyKeepMine;
    procedure KeepMineFromTheBarHidesItUntilTheFileChanges;
    procedure MergeFromTheBarSavesBothSides;
    procedure MergeFromTheBarKeepsTheCaretLine;
    procedure EveryChangeBarActionIsACommand;
    procedure ReloadFromDiskOnAModifiedFileSaysItDiscards;
    procedure AnIdlePollLeavesTheBarAlone;
    procedure AReopenedFileShowsNoStaleBar;
  end;

implementation

uses
  LazUTF8, Types, Graphics;

const
  OverlaysTreeRemovalDeadlineMs = QWord(30000);
  RenameSourceLine = 'const OldName = 1; Twice = OldName;';
  RenamedSourceLine = 'const NewName = 1; Twice = NewName;';

function OverlaysProjectFolder(const AName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-overlays-' + AName + PathDelim;
  ForceDirectories(Result);
end;

procedure TMainFormOverlaysTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-overlays-'));
  FForm := TQueuedTerminalMainForm.Create(nil);
  FDialogs := TFakeAppDialogs.Create;
  FForm.SetDialogsForTest(FDialogs);
  FDialogs.UnsavedChoice := tucDiscard;
  while FForm.Controller.Documents.Count > 0 do
    AssertTrue('a restored document closes',
      FForm.Controller.CloseDocument(FForm.Controller.Documents.Count - 1));
  FForm.RefreshDocumentStrip;
end;

procedure TMainFormOverlaysTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FreeAndNil(FForm);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  if FRoot <> '' then
  begin
    Removed := RemoveTestTree(FRoot,
      GetTickCount64 + OverlaysTreeRemovalDeadlineMs, FailedPath);
    FRoot := '';
    AssertTrue('the overlays test tree is removed: ' + FailedPath, Removed);
  end;
  inherited TearDown;
end;

function TMainFormOverlaysTests.Child(const AName: string): TComponent;
begin
  Result := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench holds ' + AName, Result);
end;

function TMainFormOverlaysTests.Editor: TATSynEdit;
begin
  Result := Child('CodeEditor') as TATSynEdit;
end;

function TMainFormOverlaysTests.TypedLineText: string;
begin
  Result := string(Editor.Strings.Lines[1]);
end;

procedure TMainFormOverlaysTests.CollectData(Sender: TObject;
  const AData: RawByteString);
begin
  FDataSink := FDataSink + AData;
end;

procedure TMainFormOverlaysTests.Press(AKey: Word; AShift: TShiftState);
var
  Key: Word;
begin
  Key := AKey;
  FForm.OnKeyDown(FForm, Key, AShift);
  AssertEquals('the key is consumed', 0, Key);
end;

procedure TMainFormOverlaysTests.Type_(const AText: string);
begin
  Editor.DoCommand(cCommand_TextInsert, TATCommandInvoke.Internal,
    UnicodeString(AText));
end;

procedure TMainFormOverlaysTests.OpenUnitWithPrefix(const APrefix: string);
var
  Folder, Path: string;
begin
  Folder := IncludeTrailingPathDelimiter(GetTempDir(False)) +
    'tyfpcode-overlays-completion' + PathDelim;
  ForceDirectories(Folder);
  CopyTestFile(LpiFixturePath('build_modes.lpi'), Folder + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'), Folder + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'), Folder + 'helper.pas');
  AssertTrue('a project opens, so language features are available',
    FForm.OpenDocument(Folder + 'build_modes.lpi'));
  Path := FRoot + 'typed.pas';
  WriteTestFile(Path, 'unit typed;'#13#10 + APrefix + #13#10'end.'#13#10);
  AssertTrue('the unit opens', FForm.OpenDocument(Path));
  Editor.DoCaretSingle(Length(APrefix), 1);
  FForm.ActiveControl := Editor;
  FForm.Preferences.Put(PrefHintKeywords, OptionOff);
  FForm.Preferences.Put(PrefHintSnippets, OptionOff);
end;

procedure TMainFormOverlaysTests.Answer;
var
  Response: TTyLangResponse;
begin
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('Foo', 'Var', '', 0, 0, 0);
  Response.AddItem('FooBar', 'Procedure', '', 0, 0, 0);
  Response.AddItem('Bar', 'Const', '', 0, 0, 0);
  FForm.Controller.HandleLanguageResponse(nil, lrkCompletion, Response);
  FForm.Poll;
end;

procedure TMainFormOverlaysTests.OpenCompletion(const APrefix: string);
begin
  OpenUnitWithPrefix(APrefix);
  Press(VK_SPACE, [ssCtrl]);
  Answer;
end;

procedure TMainFormOverlaysTests.CompletionIsAListViewBesideTheCaret;
var
  List: TComponent;
  Rows: TStringArray;
begin
  OpenCompletion('F');
  List := Child('CompletionList');
  AssertTrue('the completion is a list view', List is TTyListView);
  AssertTrue('it is shown', CompletionFrame.Visible);
  AssertTrue('inside the code host',
    CompletionFrame.Parent = Child('CodeHost'));
  AssertEquals('480 wide', 480, CompletionFrame.Width);
  AssertTrue('as high as its rows need', CompletionFrame.Height < 120);
  Rows := FForm.CompletionRowsForTest;
  AssertEquals('Foo and FooBar match F', 2, Length(Rows));
  AssertEquals('in answer order', 'Foo', Rows[0]);
  AssertEquals('then', 'FooBar', Rows[1]);
  AssertEquals('the first is selected', 0, FForm.CompletionSelectedForTest);
end;

procedure TMainFormOverlaysTests.TypingNarrowsTheCompletion;
begin
  OpenCompletion('F');
  AssertEquals('prefix F', 2, Length(FForm.CompletionRowsForTest));
  Type_('o');
  AssertEquals('Fo', 2, Length(FForm.CompletionRowsForTest));
  Type_('o');
  AssertEquals('Foo', 2, Length(FForm.CompletionRowsForTest));
  Type_('B');
  FForm.Poll;
  AssertEquals('FooB leaves one', 1, Length(FForm.CompletionRowsForTest));
  AssertEquals('FooBar', 'FooBar', FForm.CompletionRowsForTest[0]);
  AssertEquals('and it is selected', 0, FForm.CompletionSelectedForTest);
end;

procedure TMainFormOverlaysTests.EnterInsertsTheSelectedItem;
begin
  OpenCompletion('F');
  Press(VK_DOWN, []);
  Press(VK_RETURN, []);
  AssertEquals('the item completes the word', 'FooBar', TypedLineText);
  AssertEquals('and the list is closed', 0,
    Length(FForm.CompletionRowsForTest));
end;

procedure TMainFormOverlaysTests.EscapeClosesAndKeepsTheText;
begin
  OpenCompletion('F');
  Press(VK_ESCAPE, []);
  AssertFalse('the list is closed',
    CompletionFrame.Visible);
  AssertEquals('the text is as typed', 'F', TypedLineText);
end;

procedure TMainFormOverlaysTests.TheEditorKeepsFocusWhileTheListIsOpen;
var
  Before: TWinControl;
  List: TTyListView;
begin
  ShowForm;
  OpenUnitWithPrefix('F');
  Before := FForm.ActiveControl;
  AssertTrue('the editor is the active control', Before = Editor);
  Press(VK_SPACE, [ssCtrl]);
  Answer;
  List := Child('CompletionList') as TTyListView;
  AssertTrue('the list is open', CompletionFrame.Visible);
  AssertFalse('the list does not take the tab stop', List.TabStop);
  AssertFalse('the list does not hold focus', List.Focused);
  AssertTrue('the active control is unchanged', FForm.ActiveControl = Before);
end;

procedure TMainFormOverlaysTests.ADoubleClickedRowInsertsAndRefocusesTheEditor;
var
  List: TTyListView;
  RowY: Integer;
begin
  ShowForm;
  OpenCompletion('F');
  List := Child('CompletionList') as TTyListView;
  AssertTrue('the list is open', CompletionFrame.Visible);
  RowY := 0;
  while (RowY < List.ClientHeight) and (List.GetItemAt(40, RowY) <> 1) do
    Inc(RowY);
  AssertTrue('the second row is on screen', RowY < List.ClientHeight);
  DoubleClickAt(List, 40, RowY);
  AssertTrue('the list outlives its own activation',
    CompletionFrame.Visible);
  FForm.Poll;
  AssertEquals('the double-clicked row completes the word', 'FooBar',
    TypedLineText);
  AssertFalse('the list closes', CompletionFrame.Visible);
  AssertTrue('and the editor is the active control',
    FForm.ActiveControl = Editor);
end;

procedure TMainFormOverlaysTests.NearTheBottomTheListOpensAboveTheCaret;
var
  Body, Path: string;
  CaretTop, Index, Line: Integer;
  Host: TWinControl;
  List: TControl;
begin
  ShowForm;
  OpenUnitWithPrefix('F');
  Body := 'unit tall;'#13#10;
  for Index := 1 to 200 do
    Body := Body + 'F'#13#10;
  Path := FRoot + 'tall.pas';
  WriteTestFile(Path, Body + 'end.'#13#10);
  AssertTrue('the tall unit opens', FForm.OpenDocument(Path));
  FForm.Poll;
  Application.ProcessMessages;
  Line := Editor.GetVisibleLines - 2;
  AssertTrue('the editor shows a screen of lines', Line > 10);
  Editor.DoCaretSingle(1, Line);
  FForm.ActiveControl := Editor;
  Press(VK_SPACE, [ssCtrl]);
  Answer;
  List := CompletionFrame;
  Host := Child('CodeHost') as TWinControl;
  AssertTrue('the list is open', List.Visible);
  CaretTop := Editor.Top + Editor.CaretPosToClientPos(Point(1, Line)).Y;
  AssertTrue(Format('there is no room below the caret: %d + %d > %d',
    [CaretTop, List.Height, Host.ClientHeight]),
    CaretTop + List.Height > Host.ClientHeight);
  AssertTrue(Format('the list ends inside the host: %d + %d <= %d',
    [List.Top, List.Height, Host.ClientHeight]),
    List.Top + List.Height <= Host.ClientHeight);
  AssertTrue(Format('it opens above the caret line: %d + %d <= %d',
    [List.Top, List.Height, CaretTop]), List.Top + List.Height <= CaretTop);
  AssertTrue('and starts inside the host', List.Top >= 0);
end;

procedure TMainFormOverlaysTests.UpAndDownMoveTheSelection;
begin
  OpenCompletion('F');
  Press(VK_DOWN, []);
  AssertEquals('down', 1, FForm.CompletionSelectedForTest);
  Press(VK_DOWN, []);
  AssertEquals('down stops at the last row', 1,
    FForm.CompletionSelectedForTest);
  Press(VK_UP, []);
  AssertEquals('up', 0, FForm.CompletionSelectedForTest);
  Press(VK_NEXT, []);
  AssertEquals('page down goes to the end', 1,
    FForm.CompletionSelectedForTest);
  Press(VK_PRIOR, []);
  AssertEquals('page up goes to the start', 0,
    FForm.CompletionSelectedForTest);
end;

procedure TMainFormOverlaysTests.AnAnswerAfterMoreLettersIsNarrowed;
begin
  OpenUnitWithPrefix('F');
  Press(VK_SPACE, [ssCtrl]);
  Type_('o');
  Type_('o');
  Type_('B');
  Answer;
  AssertEquals('an answer that comes while typing goes on is narrowed', 1,
    Length(FForm.CompletionRowsForTest));
  AssertEquals('FooBar', FForm.CompletionRowsForTest[0]);
end;

procedure TMainFormOverlaysTests.AnAnswerAfterEscapeShowsNothing;
var
  Key: Word;
begin
  OpenUnitWithPrefix('F');
  Press(VK_SPACE, [ssCtrl]);
  Key := VK_ESCAPE;
  FForm.OnKeyDown(FForm, Key, []);
  Answer;
  AssertEquals('an answer the user dismissed shows nothing', 0,
    Length(FForm.CompletionRowsForTest));
end;

procedure TMainFormOverlaysTests.AnAnswerForAnotherDocumentShowsNothing;
var
  Other: string;
begin
  OpenUnitWithPrefix('F');
  Press(VK_SPACE, [ssCtrl]);
  Other := FRoot + 'other.pas';
  WriteTestFile(Other, 'unit other;'#13#10'F'#13#10'end.'#13#10);
  AssertTrue('another unit opens', FForm.OpenDocument(Other));
  Editor.DoCaretSingle(1, 1);
  Editor.OnChangeCaretPos(Editor);
  AssertTrue('it stands at the version the request was made at',
    FForm.Controller.Document.Version = 0);
  Answer;
  AssertEquals('the answer for the first unit shows nothing in the second',
    0, Length(FForm.CompletionRowsForTest));
end;

procedure TMainFormOverlaysTests.CtrlSpaceInTheSearchBoxIsLeftToIt;
var
  Key: Word;
begin
  OpenUnitWithPrefix('F');
  FForm.ActiveControl := FindOwnedComponent(Child('SearchFrame'),
    'QueryEdit') as TWinControl;
  Key := VK_SPACE;
  FForm.OnKeyDown(FForm, Key, [ssCtrl]);
  AssertEquals('Ctrl+Space is left to the search box', VK_SPACE, Key);
  Key := VK_J;
  FForm.OnKeyDown(FForm, Key, [ssCtrl]);
  AssertEquals('and so is Ctrl+J', VK_J, Key);
  Answer;
  AssertEquals('no list shows', 0, Length(FForm.CompletionRowsForTest));
end;

procedure TMainFormOverlaysTests.LeavingTheLineClosesTheList;
begin
  OpenCompletion('F');
  Editor.DoCaretSingle(0, 0);
  Editor.OnChangeCaretPos(Editor);
  AssertEquals('the list closes', 0, Length(FForm.CompletionRowsForTest));
end;

procedure TMainFormOverlaysTests.AnotherCharacterClosesTheList;
begin
  OpenCompletion('F');
  Type_(' ');
  AssertEquals('a space closes it', 0, Length(FForm.CompletionRowsForTest));
end;

procedure TMainFormOverlaysTests.TypingPastTheLastMatchClosesTheList;
begin
  OpenCompletion('F');
  Type_('z');
  FForm.Poll;
  AssertEquals('no row matches Fz', 0, Length(FForm.CompletionRowsForTest));
  AssertFalse('so the list is closed',
    CompletionFrame.Visible);
end;

function TMainFormOverlaysTests.CompletionFrame: TControl;
begin
  Result := Child('CompletionFrame') as TControl;
end;

function TMainFormOverlaysTests.QueryEdit: TTyEdit;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(Child('QuickPickFrame'), 'QueryEdit');
  AssertTrue('the quick pick has a query edit', Found is TTyEdit);
  Result := TTyEdit(Found);
end;

procedure TMainFormOverlaysTests.SendKeyTo(AControl: TWinControl;
  AKey: Word);
begin
  Windows.SendMessage(AControl.Handle, WM_KEYDOWN, AKey, 0);
  Windows.SendMessage(AControl.Handle, WM_KEYUP, AKey, LPARAM($C0000000));
end;

procedure TMainFormOverlaysTests.SendChordTo(AControl: TWinControl;
  AKey: Word; AShift: TShiftState);
var
  Held: TKeyboardState;
  Saved: TKeyboardState;
begin
  Saved := Default(TKeyboardState);
  AssertTrue('the keyboard state is readable', GetKeyboardState(Saved));
  Held := Saved;
  if ssCtrl in AShift then
    Held[VK_CONTROL] := $80;
  if ssShift in AShift then
    Held[VK_SHIFT] := $80;
  SetKeyboardState(Held);
  try
    SendKeyTo(AControl, AKey);
  finally
    SetKeyboardState(Saved);
  end;
end;

procedure TMainFormOverlaysTests.ClickAt(AControl: TWinControl; X, Y: Integer);
var
  Since: QWord;
  Where: LPARAM;
begin
  Since := GetTickCount64 - FLastClickTick;
  if Since <= 2 * GetDoubleClickTime then
    Sleep(2 * GetDoubleClickTime - Since);
  Where := LPARAM((Y shl 16) or (X and $FFFF));
  Windows.SendMessage(AControl.Handle, WM_LBUTTONDOWN, MK_LBUTTON, Where);
  Windows.SendMessage(AControl.Handle, WM_LBUTTONUP, 0, Where);
  FLastClickTick := GetTickCount64;
end;

procedure TMainFormOverlaysTests.PointAt(AControl: TControl; X, Y: Integer);
var
  Actual, Where: TPoint;
begin
  if not FCursorMoved then
  begin
    FCursorBefore := Mouse.CursorPos;
    FCursorMoved := True;
  end;
  Where := AControl.ClientToScreen(Point(X, Y));
  Mouse.CursorPos := Where;
  Actual := Mouse.CursorPos;
  AssertTrue(Format('the cursor is over %s at %d,%d, not %d,%d ' +
    '(form %d,%d %dx%d, screen %dx%d)', [AControl.Name, Where.X, Where.Y,
    Actual.X, Actual.Y, FForm.Left, FForm.Top, FForm.Width, FForm.Height,
    Screen.Width, Screen.Height]), (Actual.X = Where.X) and
    (Actual.Y = Where.Y));
end;

procedure TMainFormOverlaysTests.RestoreCursor;
begin
  if not FCursorMoved then
    Exit;
  FCursorMoved := False;
  Mouse.CursorPos := FCursorBefore;
end;

procedure TMainFormOverlaysTests.DoubleClickAt(AControl: TWinControl;
  X, Y: Integer);
var
  Since: QWord;
  Where: LPARAM;
begin
  Since := GetTickCount64 - FLastClickTick;
  if Since <= 2 * GetDoubleClickTime then
    Sleep(2 * GetDoubleClickTime - Since);
  Where := LPARAM((Y shl 16) or (X and $FFFF));
  Windows.SendMessage(AControl.Handle, WM_LBUTTONDOWN, MK_LBUTTON, Where);
  Windows.SendMessage(AControl.Handle, WM_LBUTTONUP, 0, Where);
  Windows.SendMessage(AControl.Handle, WM_LBUTTONDBLCLK, MK_LBUTTON, Where);
  Windows.SendMessage(AControl.Handle, WM_LBUTTONUP, 0, Where);
  FLastClickTick := GetTickCount64;
end;

procedure TMainFormOverlaysTests.ShowForm;
begin
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  FForm.Poll;
end;

procedure TMainFormOverlaysTests.TakeActivationAway;
begin
  QuickPickWindow.Perform(CM_DEACTIVATE, 0, 0);
end;

function TMainFormOverlaysTests.QuickPickWindow: TCustomForm;
begin
  AssertTrue('the quick pick is showing', FForm.QuickPickShowing);
  Result := GetParentForm(QueryEdit);
  AssertTrue('the quick pick is a window of its own',
    Assigned(Result) and (Result <> FForm));
end;

function TMainFormOverlaysTests.QueryHoldsTheFocus: Boolean;
begin
  Result := QuickPickWindow.ActiveControl = QueryEdit;
end;

procedure TMainFormOverlaysTests.TypeInto(AControl: TWinControl;
  const AText: string);
var
  Index: Integer;
  Key: Word;
begin
  for Index := 1 to Length(AText) do
  begin
    Key := Lo(Windows.VkKeyScanW(WideChar(AText[Index])));
    Windows.SendMessage(AControl.Handle, WM_KEYDOWN, Key, 0);
    Windows.SendMessage(AControl.Handle, WM_CHAR, Ord(AText[Index]), 0);
    Windows.SendMessage(AControl.Handle, WM_KEYUP, Key, LPARAM($C0000000));
  end;
end;

procedure TMainFormOverlaysTests.OpenPlainUnit;
var
  Path: string;
begin
  Path := FRoot + 'plain.pas';
  WriteTestFile(Path, 'unit plain;'#13#10'end.'#13#10);
  AssertTrue('the unit opens', FForm.OpenDocument(Path));
  AssertTrue('the editor shows it', Editor.CanFocus);
end;

procedure TMainFormOverlaysTests.TheCommandCenterDropsFromTheTitleBar;
var
  Button: TControl;
  ButtonBottom: Integer;
  Popup: TCustomForm;
  Titles: TStringArray;
begin
  AssertFalse('the quick pick starts closed', FForm.QuickPickShowing);
  Press(VK_P, [ssCtrl, ssShift]);
  AssertTrue('Ctrl+Shift+P shows the quick pick', FForm.QuickPickShowing);
  Titles := FForm.QuickPickTitlesForTest;
  AssertTrue('it lists the commands', Length(Titles) >= 12);
  AssertEquals('the first command', 'Open...', Titles[0]);
  Popup := QuickPickWindow;
  AssertTrue('typing goes to its query', QueryHoldsTheFocus);
  Button := FForm.CommandCenterButton;
  ButtonBottom := Button.ClientToScreen(Point(0, Button.Height)).Y;
  AssertTrue(Format('it drops below the title box: %d >= %d',
    [Popup.Top, ButtonBottom]), Popup.Top >= ButtonBottom);
end;

procedure TMainFormOverlaysTests.DownMovesTheSelectionFromTheQuery;
begin
  FForm.OpenCommandCenter;
  AssertEquals('the first enabled command is selected', 0,
    FForm.QuickPickSelectedForTest);
  SendKeyTo(QueryEdit, VK_DOWN);
  AssertEquals('Down moves one row', 1, FForm.QuickPickSelectedForTest);
  SendKeyTo(QueryEdit, VK_NEXT);
  AssertEquals('PgDn moves eleven rows', 12, FForm.QuickPickSelectedForTest);
  SendKeyTo(QueryEdit, VK_PRIOR);
  AssertEquals('PgUp moves back eleven rows', 1,
    FForm.QuickPickSelectedForTest);
  SendKeyTo(QueryEdit, VK_UP);
  AssertEquals('Up moves back one row', 0, FForm.QuickPickSelectedForTest);
  AssertTrue('the query keeps focus', QueryHoldsTheFocus);
  AssertTrue('the quick pick stays open', FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.EnterRunsTheSelectedCommand;
var
  FindBar: TControl;
  Titles: TStringArray;
begin
  FindBar := Child('FindBar') as TControl;
  AssertFalse('the find bar starts hidden', FindBar.Visible);
  OpenPlainUnit;
  FForm.OpenCommandCenter;
  TypeInto(QueryEdit, 'workbench.replace');
  AssertEquals('what was typed is the query', 'workbench.replace',
    QueryEdit.Text);
  Titles := FForm.QuickPickTitlesForTest;
  AssertEquals('typing narrows the list', 1, Length(Titles));
  AssertEquals('to Replace', 'Replace...', Titles[0]);
  SendKeyTo(QueryEdit, VK_RETURN);
  FForm.Poll;
  AssertTrue('Enter runs Replace', FindBar.Visible);
  AssertFalse('and closes the quick pick', FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.ThePopoversScaleWithTheWindow;
var
  Before, Dots: Integer;
  Frame: TWinControl;
begin
  FForm.OpenCommandCenter;
  FForm.CloseCommandCenter;
  Frame := Child('QuickPickFrame') as TWinControl;
  Before := Frame.Width;
  Dots := FForm.PixelsPerInch;
  FForm.AutoAdjustLayout(lapAutoAdjustForDPI, Dots, Dots * 2,
    FForm.Width, FForm.Width * 2);
  FForm.OpenCommandCenter;
  AssertEquals('a popover opens at the size of a window that moved to a ' +
    'finer screen', Before * 2, Frame.Width);
  FForm.CloseCommandCenter;
  FForm.OpenCommandCenter;
  AssertEquals('and does not grow again', Before * 2, Frame.Width);
  FForm.CloseCommandCenter;
end;

procedure TMainFormOverlaysTests.ThePopoversKeepTheirWindowsBetweenShows;
var
  List: TWinControl;
  QueryHandle, ListHandle: THandle;
begin
  FForm.OpenCommandCenter;
  FForm.CloseCommandCenter;
  FForm.OpenCommandCenter;
  QueryHandle := QueryEdit.Handle;
  FForm.CloseCommandCenter;
  AssertTrue('a closed Command Center keeps its query box',
    QueryEdit.HandleAllocated);
  FForm.OpenCommandCenter;
  AssertTrue('the query box is not built again',
    QueryEdit.Handle = QueryHandle);
  AssertTrue('and still takes the keyboard', QueryHoldsTheFocus);
  FForm.CloseCommandCenter;

  List := Child('NotificationsList') as TWinControl;
  FForm.OpenNotifications;
  FForm.CloseNotifications;
  FForm.OpenNotifications;
  ListHandle := List.Handle;
  FForm.CloseNotifications;
  FForm.OpenNotifications;
  AssertTrue('the notification list is not built again',
    List.Handle = ListHandle);
end;

procedure TMainFormOverlaysTests.AChosenCommandDoesNotWaitForTheTick;
var
  Deadline: QWord;
  FindBar: TControl;
begin
  FindBar := Child('FindBar') as TControl;
  OpenPlainUnit;
  FForm.OpenCommandCenter;
  TypeInto(QueryEdit, 'workbench.replace');
  (Child('PollTimer') as TTimer).Enabled := False;
  SendKeyTo(QueryEdit, VK_RETURN);
  Deadline := GetTickCount64 + 60000;
  while not FindBar.Visible and (GetTickCount64 < Deadline) do
  begin
    Application.ProcessMessages;
    Sleep(1);
  end;
  AssertTrue('the command runs once the key is handled', FindBar.Visible);
end;

procedure TMainFormOverlaysTests.CtrlPOpensQuickOpen;
var
  Details: TStringArray;
  Index: Integer;
  Titles: TStringArray;
begin
  OpenPlainUnit;
  Press(VK_P, [ssCtrl]);
  AssertTrue('Ctrl+P shows the quick pick', FForm.QuickPickShowing);
  Titles := FForm.QuickPickTitlesForTest;
  Details := FForm.QuickPickDetailsForTest;
  AssertTrue('the open unit lists', Length(Titles) >= 1);
  for Index := 0 to High(Details) do
    AssertTrue('only files list: ' + Titles[Index] + ' ' + Details[Index],
      (Pos('Document', Details[Index]) = 1) or
      (Pos('Recent', Details[Index]) = 1) or
      (Pos('Project file', Details[Index]) = 1) or
      (Pos('Workspace file', Details[Index]) = 1));
  TypeInto(QueryEdit, 'PLAIN.PAS');
  Titles := FForm.QuickPickTitlesForTest;
  AssertTrue('typing filters the files', Length(Titles) >= 1);
  for Index := 0 to High(Titles) do
    AssertTrue('each row names the unit: ' + Titles[Index],
      Pos('plain.pas', LowerCase(Titles[Index])) > 0);
end;

procedure TMainFormOverlaysTests.EscapeReturnsFocusToTheEditor;
begin
  OpenPlainUnit;
  FForm.ActiveControl := FForm.CommandCenterButton;
  Press(VK_P, [ssCtrl, ssShift]);
  AssertTrue('the quick pick is open', FForm.QuickPickShowing);
  SendKeyTo(QueryEdit, VK_ESCAPE);
  AssertFalse('Escape closes it', FForm.QuickPickShowing);
  AssertTrue('and focus returns to the editor',
    FForm.ActiveControl = Editor);
end;

function TMainFormOverlaysTests.SearchBox: TWinControl;
begin
  Result := FindOwnedComponent(Child('SearchFrame'), 'QueryEdit') as
    TWinControl;
end;

function TMainFormOverlaysTests.ShowTerminalBesideAUnit: TWinControl;
begin
  ShowForm;
  OpenPlainUnit;
  FForm.StageShelfForTest('terminal', False);
  Application.ProcessMessages;
  FocusTerminal;
  Result := Child('TerminalControl') as TWinControl;
end;

function TMainFormOverlaysTests.ShowSearchBesideAUnit: TWinControl;
begin
  ShowForm;
  OpenPlainUnit;
  Press(VK_F, [ssCtrl, ssShift]);
  Application.ProcessMessages;
  Result := SearchBox;
  AssertTrue('the search box is the active control',
    FForm.ActiveControl = Result);
end;

procedure TMainFormOverlaysTests.EscapeFromTheQuickPickReturnsToTheTerminal;
var
  Terminal: TWinControl;
begin
  Terminal := ShowTerminalBesideAUnit;
  SendChordTo(Terminal, VK_P, [ssCtrl, ssShift]);
  AssertTrue('the quick pick is open', FForm.QuickPickShowing);
  SendKeyTo(QueryEdit, VK_ESCAPE);
  AssertFalse('Escape closes it', FForm.QuickPickShowing);
  AssertTrue('and focus returns to the terminal',
    FForm.ActiveControl = Terminal);
end;

procedure TMainFormOverlaysTests.EscapeFromTheQuickPickReturnsToTheSearchBox;
var
  Search: TWinControl;
begin
  Search := ShowSearchBesideAUnit;
  Press(VK_P, [ssCtrl, ssShift]);
  AssertTrue('the quick pick is open', FForm.QuickPickShowing);
  SendKeyTo(QueryEdit, VK_ESCAPE);
  AssertFalse('Escape closes it', FForm.QuickPickShowing);
  AssertTrue('and focus returns to the search box',
    FForm.ActiveControl = Search);
end;

procedure TMainFormOverlaysTests.AClickOutsideTheQuickPickKeepsTheFocusItMoved;
var
  Terminal: TWinControl;
begin
  Terminal := ShowTerminalBesideAUnit;
  Press(VK_F, [ssCtrl, ssShift]);
  FocusTerminal;
  SendChordTo(Terminal, VK_P, [ssCtrl, ssShift]);
  AssertTrue('the quick pick is open', FForm.QuickPickShowing);
  FForm.ActiveControl := SearchBox;
  try
    PointAt(SearchBox, SearchBox.Width div 2, SearchBox.Height div 2);
    TakeActivationAway;
  finally
    RestoreCursor;
  end;
  AssertFalse('losing activation closes it', FForm.QuickPickShowing);
  AssertTrue('and the control the click focused keeps the focus',
    FForm.ActiveControl = SearchBox);
end;

procedure TMainFormOverlaysTests.CtrlShiftPInTheQuickPickClosesIt;
begin
  Press(VK_P, [ssCtrl, ssShift]);
  AssertTrue('the quick pick is open', FForm.QuickPickShowing);
  SendChordTo(QueryEdit, VK_P, [ssCtrl, ssShift]);
  AssertEquals('the chord types nothing into the query', '', QueryEdit.Text);
  FForm.Poll;
  AssertFalse('Ctrl+Shift+P in the quick pick closes it',
    FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.TheTitleBoxClosesAnOpenQuickPick;
begin
  FForm.CommandCenterButton.Click;
  AssertTrue('the title box opens the quick pick', FForm.QuickPickShowing);
  FForm.CommandCenterButton.Click;
  AssertFalse('and closes it again', FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.ThePollTickLeavesItOpen;
var
  Tick: Integer;
begin
  OpenPlainUnit;
  FForm.OpenCommandCenter;
  TypeInto(QueryEdit, 'build');
  for Tick := 1 to 3 do
    FForm.Poll;
  AssertTrue('the poll tick leaves the quick pick open',
    FForm.QuickPickShowing);
  AssertEquals('with its query', 'build', QueryEdit.Text);
  AssertTrue('and its rows', Length(FForm.QuickPickTitlesForTest) > 0);
  AssertTrue('and its focus', QueryHoldsTheFocus);
end;

function TMainFormOverlaysTests.ToastWindow: TCustomForm;
var
  Index: Integer;
begin
  Result := nil;
  for Index := 0 to Screen.FormCount - 1 do
    if (Screen.Forms[Index] is TTyNotificationWindow) and
      Screen.Forms[Index].Visible then
    begin
      AssertNull('one toast window shows', Result);
      Result := Screen.Forms[Index];
    end;
  AssertNotNull('the toast has a window', Result);
end;

procedure TMainFormOverlaysTests.AToastStaysInsideTheWindow;
var
  Area, Card, Client: TRect;
  Origin: TPoint;
  StatusTop: Integer;
begin
  Area := Screen.WorkAreaRect;
  FForm.SetBounds(Area.Left + 40, Area.Top + 40,
    (Area.Right - Area.Left) * 2 div 3, (Area.Bottom - Area.Top) * 2 div 3);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  FForm.Poll;
  FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  Application.ProcessMessages;
  AssertEquals('the build toasts one card', 1, FForm.ToastCardCount);
  AssertTrue('and shows it', FForm.ToastCards[0].Showing);
  AssertTrue('its window has a place',
    Windows.GetWindowRect(ToastWindow.Handle, Card));
  Origin := FForm.ClientOrigin;
  Client := Bounds(Origin.X, Origin.Y, FForm.ClientWidth, FForm.ClientHeight);
  StatusTop := (Child('StatusBarControl') as TControl).ClientToScreen(
    Point(0, 0)).Y;
  AssertTrue(Format('the card %d,%d-%d,%d lies inside the client area ' +
    '%d,%d-%d,%d', [Card.Left, Card.Top, Card.Right, Card.Bottom,
    Client.Left, Client.Top, Client.Right, Client.Bottom]),
    (Card.Left >= Client.Left) and (Card.Top >= Client.Top) and
    (Card.Right <= Client.Right) and (Card.Bottom <= Client.Bottom));
  AssertTrue(Format('and its bottom %d is at or above the status bar''s ' +
    'top %d', [Card.Bottom, StatusTop]), Card.Bottom <= StatusTop);
end;

procedure TMainFormOverlaysTests.AToastShowsWhileTheQuickPickStaysOpen;
begin
  ShowForm;
  OpenPlainUnit;
  FForm.OpenCommandCenter;
  AssertTrue('the quick pick is open', FForm.QuickPickShowing);
  FForm.StageBuildOperationForTest('demo.lpi');
  FForm.NoteControllerTransition(aosBuilding, aosIdle, True, 0, False);
  Application.ProcessMessages;
  FForm.Poll;
  AssertTrue('a toast leaves the quick pick open', FForm.QuickPickShowing);
  AssertTrue('and its focus', QueryHoldsTheFocus);
  AssertEquals('the toast is posted', 1, FForm.ToastCardCount);
  AssertTrue('and its card shows at once', FForm.ToastCards[0].Showing);
  Application.ProcessMessages;
  FForm.Poll;
  AssertTrue('the card leaves the quick pick open', FForm.QuickPickShowing);
  AssertTrue('and its focus too', QueryHoldsTheFocus);
end;

procedure TMainFormOverlaysTests.NoOverlayPanelsRemain;
begin
  AssertNull('no command center panel', FindOwnedComponent(FForm,
    'CommandCenterHost'));
  AssertNull('no operations panel', FindOwnedComponent(FForm,
    'OperationsHost'));
  AssertNull('no keybindings panel', FindOwnedComponent(FForm,
    'KeybindingsHost'));
  AssertNull('no command center list box', FindOwnedComponent(FForm,
    'CommandCenterList'));
  AssertNull('no operations list box', FindOwnedComponent(FForm,
    'OperationsList'));
  AssertNull('no keybindings list box', FindOwnedComponent(FForm,
    'KeybindingsList'));
  AssertTrue('the quick pick lists in a list view',
    Child('ResultsList') is TTyListView);
end;

procedure TMainFormOverlaysTests.AClickOnTheTitleBoxThatClosesItDoesNotReopenIt;
var
  Bar: TTyStatusBar;
  Button: TWinControl;
begin
  ShowForm;
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Button := FForm.CommandCenterButton;
  FForm.OpenCommandCenter;
  try
    PointAt(Button, Button.Width div 4, Button.Height div 2);
    TakeActivationAway;
    AssertTrue('a press on the title box leaves the quick pick to it',
      FForm.QuickPickShowing);
    ClickAt(Button, Button.Width div 4, Button.Height div 2);
    AssertFalse('the press that took activation away does not reopen it',
      FForm.QuickPickShowing);
    ClickAt(Button, Button.Width div 2, Button.Height div 2);
    AssertTrue('the next click on the title box opens it',
      FForm.QuickPickShowing);
    PointAt(Bar, Bar.Width div 2, Bar.Height div 2);
    TakeActivationAway;
    AssertFalse('losing activation closes the quick pick',
      FForm.QuickPickShowing);
    FForm.Poll;
    PointAt(Button, 3 * Button.Width div 4, Button.Height div 2);
    ClickAt(Button, 3 * Button.Width div 4, Button.Height div 2);
    AssertTrue('a click after the poll tick is a click of its own',
      FForm.QuickPickShowing);
  finally
    RestoreCursor;
  end;
end;

procedure TMainFormOverlaysTests.AClickOnARowKeepsTypingInTheQuery;
var
  List: TTyListView;
  Popup: TCustomForm;
  Row: Integer;
  RowY: Integer;
begin
  FForm.OpenCommandCenter;
  Popup := QuickPickWindow;
  List := Child('ResultsList') as TTyListView;
  Row := 1;
  while (Row < List.Items.Count) and
    (lisDisabled in List.Items[Row].States) do
    Inc(Row);
  AssertTrue('a command after the first is available', Row < List.Items.Count);
  RowY := 0;
  while (RowY < List.ClientHeight) and (List.GetItemAt(40, RowY) <> Row) do
    Inc(RowY);
  AssertTrue('its row is on screen', RowY < List.ClientHeight);
  ClickAt(List, 40, RowY);
  AssertEquals('the click selects the row', Row,
    FForm.QuickPickSelectedForTest);
  AssertTrue('focus goes back to the query', QueryHoldsTheFocus);
  TypeInto(Popup.ActiveControl, 'b');
  AssertEquals('a typed character lands in the query', 'b', QueryEdit.Text);
  SendChordTo(Popup.ActiveControl, VK_P, [ssCtrl, ssShift]);
  FForm.Poll;
  AssertFalse('Ctrl+Shift+P closes it after the click',
    FForm.QuickPickShowing);
end;

function TMainFormOverlaysTests.StatusPanelOf(const AText: string): Integer;
var
  Bar: TTyStatusBar;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  for Result := 0 to Bar.Panels.Count - 1 do
    if Bar.Panels[Result].Text = AText then
      Exit;
  Result := -1;
end;

function TMainFormOverlaysTests.PanelX(const AText: string): Integer;
var
  Bar: TTyStatusBar;
  Cell: TRect;
  Panel: Integer;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Panel := StatusPanelOf(AText);
  AssertTrue('a panel holds ' + AText, Panel >= 0);
  Cell := Bar.PanelRect(Panel);
  AssertFalse('the panel ' + AText + ' has a cell', IsRectEmpty(Cell));
  Result := (Cell.Left + Cell.Right) div 2;
end;

procedure TMainFormOverlaysTests.ClickStatusPanel(const AText: string);
var
  Bar: TTyStatusBar;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  ClickAt(Bar, PanelX(AText), Bar.Height div 2);
end;

procedure TMainFormOverlaysTests.OpenBuildModes;
var
  Folder: string;
begin
  Folder := OverlaysProjectFolder('modes');
  CopyTestFile(LpiFixturePath('build_modes.lpi'), Folder + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'), Folder + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'), Folder + 'helper.pas');
  AssertTrue('the project opens',
    FForm.OpenDocument(Folder + 'build_modes.lpi'));
  FForm.Poll;
end;

function TMainFormOverlaysTests.OpenGroupCopy: string;
const
  Names: array[0..2] of string = ('group_two.lpg', 'alpha.lpi', 'beta.lpi');
var
  Index: Integer;
begin
  Result := FRoot + 'group' + PathDelim;
  ForceDirectories(Result);
  for Index := 0 to High(Names) do
    CopyTestFile(LpgFixturePath(Names[Index]), Result + Names[Index]);
  AssertTrue('the group opens', FForm.OpenDocument(Result + 'group_two.lpg'));
end;

procedure TMainFormOverlaysTests.ClickingTheBuildContextOpensItsList;
var
  Details, Titles: TStringArray;
begin
  OpenBuildModes;
  AssertFalse('the quick pick starts closed', FForm.QuickPickShowing);
  ClickStatusPanel(FForm.StatusItemText(siBuildContext));
  AssertTrue('the click opens a list', FForm.QuickPickShowing);
  AssertTrue('it is the build context list',
    FForm.QuickPickListForTest = qplBuildContext);
  Titles := FForm.QuickPickTitlesForTest;
  Details := FForm.QuickPickDetailsForTest;
  AssertTrue('it lists the project and a mode',
    (Length(Titles) > 3) and (Titles[0] = 'build_modes.lpi'));
  AssertEquals('the project reads Activate', 'Activate', Details[0]);
  AssertEquals('the active project is the selected row', 'build_modes.lpi',
    Titles[FForm.QuickPickSelectedForTest]);
  AssertEquals('the default mode follows the project', '(Project default)',
    Titles[1]);
  AssertEquals('then the modes', 'Debug', Titles[2]);
end;

procedure TMainFormOverlaysTests.ChoosingAModeFromTheListSwitchesIt;
begin
  OpenBuildModes;
  ClickStatusPanel(FForm.StatusItemText(siBuildContext));
  FForm.InvokeQuickPickItemForTest('mode:Release');
  FForm.Poll;
  AssertFalse('choosing closes the list', FForm.QuickPickShowing);
  AssertEquals('the configuration follows', 'Release',
    FForm.Controller.ActiveConfiguration);
  AssertTrue('the status item names Release: ' +
    FForm.StatusItemText(siBuildContext),
    Pos('Release', FForm.StatusItemText(siBuildContext)) > 0);
  AssertTrue('and the bar shows it',
    StatusPanelOf(FForm.StatusItemText(siBuildContext)) >= 0);
end;

procedure TMainFormOverlaysTests.ChoosingATargetFromTheListSetsIt;
begin
  OpenBuildModes;
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('target:x86_64-win64');
  AssertEquals('the cpu', 'x86_64', FForm.Controller.ActiveTarget.TargetCpu);
  AssertEquals('the os', 'win64', FForm.Controller.ActiveTarget.TargetOs);
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('target:');
  AssertFalse('the default clears the target',
    FForm.Controller.ActiveTarget.HasDetails);
end;

procedure TMainFormOverlaysTests.ChoosingAProjectFromTheListActivatesIt;
var
  Folder: string;
begin
  Folder := OpenGroupCopy;
  FForm.OpenQuickPick(qplBuildContext);
  FForm.InvokeQuickPickItemForTest('project:' +
    ExpandFileName(Folder + 'beta.lpi'));
  AssertTrue('the second project is active',
    Pos('beta.lpi', FForm.Controller.ActiveProjectPath) > 0);
end;

procedure TMainFormOverlaysTests.ClickingProblemsShowsTheProblemsPanel;
begin
  OpenBuildModes;
  FForm.SelectBottomPageForTest(LayoutPageOutput);
  FForm.StageOutputLineForTest('helper.pas(2,1) Error: First failure');
  FForm.Poll;
  AssertTrue('the output page shows first',
    FForm.ShelfPageForTest = LayoutPageOutput);
  AssertTrue('the problems item is on the bar',
    FForm.StatusItemText(siProblems) <> '');
  ClickStatusPanel(FForm.StatusItemText(siProblems));
  AssertEquals('Problems is the shelf page', LayoutPageProblems,
    FForm.ShelfPageForTest);
  AssertFalse('no list opens', FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.ClickingTheBranchShowsSourceControl;
begin
  (Child('LeftBar') as TTyToolWindowBar).ActiveWindow :=
    Child('ProjectWin') as TTyToolWindow;
  FForm.ClickStatusItemForTest(siBranch);
  AssertTrue('Source Control is the left bar page',
    (Child('LeftBar') as TTyToolWindowBar).ActiveWindow =
    Child('SourceControlWin'));
  AssertFalse('no list opens', FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.ClickingTheLaunchItemOpensItsList;
var
  Folder: string;
begin
  Folder := OpenGroupCopy;
  FForm.Poll;
  ClickStatusPanel(FForm.StatusItemText(siLaunch));
  AssertTrue('the launch list opens',
    FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplLaunch));
  AssertEquals('the startup project is the current row',
    'alpha.lpi', FForm.QuickPickTitlesForTest[FForm.QuickPickSelectedForTest]);
  FForm.InvokeQuickPickItemForTest('startup:' +
    ExpandFileName(Folder + 'beta.lpi'));
  AssertEquals('the startup project follows',
    ExpandFileName(Folder + 'beta.lpi'),
    FForm.Controller.StartupProjectPath);
end;

procedure TMainFormOverlaysTests.ClickingTheToolchainOpensItsList;
begin
  FForm.Poll;
  ClickStatusPanel(FForm.StatusItemText(siToolchain));
  AssertTrue('the toolchain list opens',
    FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplToolchain));
end;

procedure TMainFormOverlaysTests.TheIndicatorSpinsOnlyWhileAnOperationRuns;
var
  Id: string;
  Indicator: TTyActivityIndicator;
begin
  Indicator := Child('StatusIndicator') as TTyActivityIndicator;
  AssertTrue('it lives on the status bar',
    Indicator.Parent = Child('StatusBarControl'));
  AssertEquals('14 wide', 14, FForm.ScaleFormTo96(Indicator.Width));
  AssertEquals('14 tall', 14, FForm.ScaleFormTo96(Indicator.Height));
  FForm.Poll;
  AssertFalse('idle, it is hidden', Indicator.Visible);
  AssertFalse('and still', Indicator.Active);
  FForm.PostNotificationForTest(ntDecision, 'Save before build', 'a.pas',
    'test');
  FForm.Poll;
  AssertEquals('a notification alone gives the activity item no text', '',
    FForm.StatusItemText(siOperations));
  AssertFalse('and spins nothing', Indicator.Visible or Indicator.Active);
  Id := FForm.Operations.StartOperation('build', 'Build', 'demo');
  FForm.Poll;
  AssertTrue('an operation shows it', Indicator.Visible);
  AssertTrue('and spins it', Indicator.Active);
  AssertTrue('inside the status bar', Indicator.Left >= 0);
  FForm.Operations.FinishOperation(Id, opsSucceeded, 'done');
  FForm.Poll;
  AssertFalse('a finished operation hides it', Indicator.Visible);
  AssertFalse('and stops it', Indicator.Active);
end;

procedure TMainFormOverlaysTests.TheProjectsWindowHasNoSelectors;
const
  Gone: array[0..9] of string = ('WorkspaceBar', 'ConfigCombo',
    'StartupCombo', 'ToolchainCombo', 'ProfileCombo', 'ProfileEdit',
    'RunProfileButton', 'TargetCpuEdit', 'TargetOsEdit', 'TargetButton');
var
  Index: Integer;
begin
  for Index := 0 to High(Gone) do
    AssertNull(Gone[Index] + ' is gone',
      FindOwnedComponent(FForm, Gone[Index]));
end;

procedure TMainFormOverlaysTests.EveryStatusListHasACommand;
const
  Commands: array[0..3] of string = ('workbench.buildcontext',
    'workbench.launch', 'workbench.toolchain', 'workbench.operations');
  Lists: array[0..3] of TTyQuickPickList = (qplBuildContext, qplLaunch,
    qplToolchain, qplOperations);
var
  Index: Integer;
begin
  for Index := 0 to High(Commands) do
  begin
    FForm.OpenQuickPick(qplCommands);
    FForm.InvokeQuickPickItemForTest(Commands[Index]);
    FForm.Poll;
    AssertTrue(Commands[Index] + ' opens a list', FForm.QuickPickShowing);
    AssertTrue(Commands[Index] + ' opens its own list',
      FForm.QuickPickListForTest = Lists[Index]);
    FForm.CloseQuickPick;
  end;
end;

procedure TMainFormOverlaysTests.RunActiveProfileNeedsAnActiveProfile;
begin
  FForm.OpenQuickPick(qplCommands);
  FForm.InvokeQuickPickItemForTest('workbench.runprofile');
  AssertEquals('nothing starts without a profile', 0,
    Ord(FForm.Controller.OperationState));
  AssertEquals('the user is told why', 1, FDialogs.Messages.Count);
end;

procedure TMainFormOverlaysTests.AStatusPressThatClosesItsListDoesNotReopenIt;
var
  Bar: TTyStatusBar;
  ContextText, LaunchText: string;
  Y: Integer;
begin
  ShowForm;
  OpenBuildModes;
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Y := Bar.Height div 2;
  ContextText := FForm.StatusItemText(siBuildContext);
  LaunchText := FForm.StatusItemText(siLaunch);
  ClickStatusPanel(ContextText);
  AssertTrue('the list opens', FForm.QuickPickShowing);
  try
    PointAt(Bar, PanelX(ContextText), Y);
    TakeActivationAway;
    AssertTrue('a press on its item leaves the list to it',
      FForm.QuickPickShowing);
    ClickAt(Bar, PanelX(ContextText), Y);
    AssertFalse('the press that closed it does not reopen it',
      FForm.QuickPickShowing);
    ClickStatusPanel(ContextText);
    AssertTrue('the next click opens it', FForm.QuickPickShowing);
    PointAt(Bar, PanelX(LaunchText), Y);
    TakeActivationAway;
    AssertTrue('a press on another item leaves the list to it',
      FForm.QuickPickShowing);
    ClickAt(Bar, PanelX(LaunchText), Y);
    AssertTrue('a press on another item opens that item''s list',
      FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplLaunch));
    PointAt(FForm.CommandCenterButton, FForm.CommandCenterButton.Width div 2,
      FForm.CommandCenterButton.Height div 2);
    TakeActivationAway;
    AssertFalse('losing activation to a click off the bar closes it',
      FForm.QuickPickShowing);
  finally
    RestoreCursor;
  end;
end;

procedure TMainFormOverlaysTests.AStatusPressClosesTheListItsCommandOpened;
var
  Bar: TTyStatusBar;
  ContextText: string;
  Y: Integer;
begin
  ShowForm;
  OpenBuildModes;
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Y := Bar.Height div 2;
  ContextText := FForm.StatusItemText(siBuildContext);
  FForm.OpenQuickPick(qplCommands);
  FForm.InvokeQuickPickItemForTest('workbench.buildcontext');
  FForm.Poll;
  AssertTrue('the command opens the build context list',
    FForm.QuickPickShowing and
    (FForm.QuickPickListForTest = qplBuildContext));
  try
    PointAt(Bar, PanelX(ContextText), Y);
    TakeActivationAway;
    ClickAt(Bar, PanelX(ContextText), Y);
    AssertFalse('a press on its status item closes it',
      FForm.QuickPickShowing);
  finally
    RestoreCursor;
  end;
end;

procedure TMainFormOverlaysTests.AClickOnTheIndicatorThatClosesTheListDoesNotReopenIt;
var
  Bar: TTyStatusBar;
  Indicator: TTyActivityIndicator;
begin
  ShowForm;
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Indicator := Child('StatusIndicator') as TTyActivityIndicator;
  FForm.Operations.StartOperation('build', 'Build', 'demo');
  FForm.Poll;
  AssertTrue('the indicator shows', Indicator.Visible);
  ClickAt(Bar, IndicatorX, Bar.Height div 2);
  AssertTrue('a click on it opens the operations list',
    FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplOperations));
  try
    PointAt(Bar, IndicatorX, Bar.Height div 2);
    TakeActivationAway;
    AssertTrue('a press on it leaves the list to it', FForm.QuickPickShowing);
    ClickAt(Bar, IndicatorX, Bar.Height div 2);
    AssertFalse('the press that closed it does not reopen it',
      FForm.QuickPickShowing);
    ClickAt(Bar, IndicatorX, Bar.Height div 2);
    AssertTrue('the next click opens it', FForm.QuickPickShowing);
  finally
    RestoreCursor;
  end;
end;

procedure TMainFormOverlaysTests.AClickOnTheSpinnerIsAClickOnItsItem;
var
  Bar: TTyStatusBar;
  Indicator: TTyActivityIndicator;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Indicator := Child('StatusIndicator') as TTyActivityIndicator;
  FForm.Operations.StartOperation('build', 'Build', 'demo');
  FForm.Poll;
  AssertTrue('the indicator shows', Indicator.Visible);
  AssertFalse('nothing is open yet', FForm.QuickPickShowing);
  ClickAt(Bar, IndicatorX, Bar.Height div 2);
  AssertTrue('a click on the spinner is a click on the operations item',
    FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplOperations));
end;

procedure TMainFormOverlaysTests.AQuickSecondPressOnTheSpinnerCountsLikeOneOnTheText;
var
  Bar: TTyStatusBar;
  Indicator: TTyActivityIndicator;
  Panel, Y: Integer;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Indicator := Child('StatusIndicator') as TTyActivityIndicator;
  Y := Bar.Height div 2;
  FForm.Operations.StartOperation('build', 'Build', 'demo');
  FForm.Poll;
  AssertTrue('the indicator shows', Indicator.Visible);
  Panel := Bar.PanelAtPos(IndicatorX, Y);
  AssertTrue('the spinner sits on the operations panel',
    (Panel >= 0) and (Bar.Panels[Panel].Control = Indicator));
  DoubleClickAt(Bar, Bar.PanelRect(Panel).Right - 4, Y);
  AssertFalse('a quick second press on the text closes the list the first opened',
    FForm.QuickPickShowing);
  DoubleClickAt(Bar, IndicatorX, Y);
  AssertFalse('and so does a quick second press on the spinner',
    FForm.QuickPickShowing);
  ClickAt(Bar, IndicatorX, Y);
  AssertTrue('a single press on the spinner still opens it',
    FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplOperations));
end;

procedure TMainFormOverlaysTests.TheCutOperationsTextLeavesTheSpinnerItsRoom;
const
  StatusCharWidth = 7;
  StatusTextPadding = 18;
var
  Bar: TTyStatusBar;
  Indicator: TTyActivityIndicator;
  Panel, Needed, Room, Wide: Integer;
  Box: TRect;
  Shown: string;

  function OperationsPanel: Integer;
  begin
    for Result := 0 to Bar.Panels.Count - 1 do
      if Bar.Panels[Result].Control = Indicator then
        Exit;
    Result := -1;
  end;

begin
  ShowForm;
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Indicator := Child('StatusIndicator') as TTyActivityIndicator;
  FForm.Operations.StartOperation('build', 'Build', 'demo');
  FForm.Poll;
  Wide := FForm.Scale96ToForm(640);
  repeat
    Dec(Wide, FForm.Scale96ToForm(8));
    FForm.Width := Wide;
    FForm.Poll;
    Panel := OperationsPanel;
    AssertTrue('the spinner sits on a panel', Panel >= 0);
    Shown := Bar.Panels[Panel].Text;
  until (Shown <> FForm.StatusItemText(siOperations)) or
    (Wide < FForm.Scale96ToForm(240));
  AssertTrue(Format('a narrow window cuts the operations text: %s at %d',
    [Shown, Wide]), Shown <> FForm.StatusItemText(siOperations));
  Box := Bar.PanelTextRect(Panel);
  Needed := UTF8Length(Shown) * StatusCharWidth + StatusTextPadding;
  Room := FForm.ScaleFormTo96(Box.Right - Box.Left);
  AssertTrue(Format('%s fits beside the spinner: %d <= %d',
    [Shown, Needed, Room]), Needed <= Room);
end;

function TMainFormOverlaysTests.IndicatorX: Integer;
var
  Indicator: TTyActivityIndicator;
begin
  Indicator := Child('StatusIndicator') as TTyActivityIndicator;
  Result := Indicator.Left + Indicator.Width div 2;
end;

procedure TMainFormOverlaysTests.OpenRenameUnit;
var
  Folder, Path: string;
begin
  Folder := OverlaysProjectFolder('rename');
  CopyTestFile(LpiFixturePath('build_modes.lpi'), Folder + 'build_modes.lpi');
  CopyTestFile(LpiFixturePath('build_modes.lpr'), Folder + 'build_modes.lpr');
  CopyTestFile(LpiFixturePath('helper.pas'), Folder + 'helper.pas');
  AssertTrue('a project opens, so language features are available',
    FForm.OpenDocument(Folder + 'build_modes.lpi'));
  FForm.Poll;
  Path := FRoot + 'renamed.pas';
  WriteTestFile(Path, 'unit renamed;'#10 + RenameSourceLine + #10'end.'#10);
  AssertTrue('the unit opens', FForm.OpenDocument(Path));
  AssertEquals('the editor shows it', RenameSourceLine, RenamedLine);
  Editor.DoCaretSingle(9, 1);
  FForm.ActiveControl := Editor;
end;

function TMainFormOverlaysTests.RenamePopover: TTyPopover;
begin
  Result := Child('RenamePopover') as TTyPopover;
end;

function TMainFormOverlaysTests.NameEdit: TTyEdit;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(Child('RenameFrame'), 'NameEdit');
  AssertTrue('the rename box has a name edit', Found is TTyEdit);
  Result := TTyEdit(Found);
end;

function TMainFormOverlaysTests.StatusLabel: TTyLabel;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(Child('RenameFrame'), 'StatusLabel');
  AssertTrue('the rename box has a status label', Found is TTyLabel);
  Result := TTyLabel(Found);
end;

function TMainFormOverlaysTests.RenameWindow: TCustomForm;
begin
  AssertTrue('the rename box is showing', RenamePopover.Showing);
  Result := GetParentForm(NameEdit);
  AssertTrue('the rename box is a window of its own',
    Assigned(Result) and (Result <> FForm));
end;

function TMainFormOverlaysTests.RenamedLine: string;
begin
  Result := string(Editor.Strings.Lines[1]);
end;

procedure TMainFormOverlaysTests.RenameTo(const AName: string;
  AShift: TShiftState);
begin
  Press(VK_F2, []);
  AssertTrue('F2 opens the rename box', RenamePopover.Showing);
  TypeInto(NameEdit, AName);
  AssertEquals('typing replaces the selected name', AName, NameEdit.Text);
  if AShift = [] then
    SendKeyTo(NameEdit, VK_RETURN)
  else
    SendChordTo(NameEdit, VK_RETURN, AShift);
  FForm.Poll;
end;

procedure TMainFormOverlaysTests.StageRename(ACorrelation: Int64);
var
  Path: string;
  Response: TTyLangResponse;
begin
  Path := FForm.Controller.Document.Path;
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.Correlation := ACorrelation;
  Response.SearchedCount := 1;
  Response.AddItem('OldName', '', Path, 2, 7, 0);
  Response.Items[0].Length := 7;
  Response.AddItem('OldName', '', Path, 2, 28, 0);
  Response.Items[1].Length := 7;
  FForm.Controller.HandleLanguageResponse(nil, lrkRename, Response);
end;

procedure TMainFormOverlaysTests.AnswerRename(ACorrelation: Int64);
begin
  StageRename(ACorrelation);
  FForm.Poll;
end;

procedure TMainFormOverlaysTests.OpenRefactorPreview;
begin
  OpenRenameUnit;
  RenameTo('NewName', [ssShift]);
  AssertTrue('Shift+Enter asks for the occurrences',
    FForm.Controller.RenameRequestPending);
  AnswerRename(FForm.Controller.RenameRequestCorrelation);
end;

procedure TMainFormOverlaysTests.F2OpensTheRenameBoxAtTheIdentifier;
begin
  OpenRenameUnit;
  Editor.DoCaretSingle(15, 1);
  Press(VK_F2, []);
  AssertFalse('F2 away from an identifier does nothing',
    RenamePopover.Showing);
  Editor.DoCaretSingle(9, 1);
  Press(VK_F2, []);
  AssertTrue('F2 on an identifier shows the rename box',
    RenamePopover.Showing);
  AssertEquals('it holds the identifier under the caret', 'OldName',
    NameEdit.Text);
  AssertEquals('all of it selected', 'OldName', NameEdit.SelText);
  AssertTrue('typing goes to the name',
    RenameWindow.ActiveControl = NameEdit);
  AssertEquals('it says how to finish',
    'Enter to rename, Shift+Enter to preview', StatusLabel.Caption);
  AssertFalse('nothing is asked yet', FForm.Controller.RenameRequestPending);
end;

procedure TMainFormOverlaysTests.EnterAppliesARenameThatNeedsNoReview;
begin
  OpenRenameUnit;
  RenameTo('NewName', []);
  AssertTrue('Enter asks for the occurrences',
    FForm.Controller.RenameRequestPending);
  AssertEquals('and says so', 'Finding occurrences...', StatusLabel.Caption);
  AssertTrue('the box waits for the answer', RenamePopover.Showing);
  AnswerRename(FForm.Controller.RenameRequestCorrelation);
  AssertEquals('both occurrences change', RenamedSourceLine, RenamedLine);
  AssertEquals('in the document too',
    UnicodeString('unit renamed;'#10 + RenamedSourceLine + #10'end.'#10),
    FForm.Controller.Document.Text);
  AssertFalse('the box closes', RenamePopover.Showing);
  AssertNull('no Refactor Preview window exists',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
  AssertFalse('nothing is left pending', FForm.Controller.PendingRenameValid);
end;

procedure TMainFormOverlaysTests.AnAppliedRenameKeepsTheCaret;
begin
  OpenRenameUnit;
  RenameTo('NewName', []);
  AnswerRename(FForm.Controller.RenameRequestCorrelation);
  AssertEquals('the rename applies', RenamedSourceLine, RenamedLine);
  AssertEquals('the caret stays on its line', 1, Editor.Carets[0].PosY);
  AssertEquals('and in its column', 9, Editor.Carets[0].PosX);
end;

procedure TMainFormOverlaysTests.ShiftEnterOpensRefactorPreview;
var
  Bar: TTyToolWindowBar;
  Corner: TTyColor;
  Frame: TControl;
  Host: TTyColor;
  Tree: TTyTreeView;
  Win: TTyToolWindow;
begin
  OpenRefactorPreview;
  AssertFalse('the box closes', RenamePopover.Showing);
  Win := Child('RefactorPreviewWin') as TTyToolWindow;
  Bar := Child('BottomBar') as TTyToolWindowBar;
  AssertTrue('the preview is in the panel', Win.Parent = Bar);
  AssertTrue('and is the active page', Bar.ActiveWindow = Win);
  AssertFalse('the panel shows', Bar.Collapsed);
  AssertEquals('it is called Refactor Preview', 'Refactor Preview',
    Win.Caption);
  AssertEquals('nothing changes before Apply', RenameSourceLine, RenamedLine);
  AssertTrue('Apply sits on its caption row',
    (Child('ApplyRenameButton') as TControl).Parent = Win.Actions);
  AssertTrue('so does Discard',
    (Child('DiscardRenameButton') as TControl).Parent = Win.Actions);
  CheckIconSizes(FForm);
  Frame := Child('RefactorPreviewFrame') as TControl;
  AssertEquals('the preview is a designed frame', 'TTyRefactorPreviewFrame',
    Frame.ClassName);
  AssertTrue('inside the window', Frame.Parent = Win);
  Tree := Child('RefactorPreviewTree') as TTyTreeView;
  AssertTrue('the tree lives in the frame', Tree.Parent = Frame);
  AssertTrue('the tree resolves the fill behind its corners',
    TyResolveParentBg(Tree, Corner));
  AssertTrue('the frame resolves the window''s background',
    TyResolveParentBg(Frame, Host));
  AssertEquals('the tree takes the window''s background at its corners',
    IntToHex(Host, 8), IntToHex(Corner, 8));
  AssertEquals('one file and its two spans', 3, Tree.Items.Count);
  AssertEquals('the span reads its line and both names',
    '2: OldName -> NewName', Tree.Items[1].Text);
  FForm.Poll;
  AssertTrue('a poll leaves the preview active', Bar.ActiveWindow = Win);
  Editor.DoCaretSingle(0, 0);
  Tree.OnNodeDblClick(Tree, Tree.Items[2].Node);
  AssertEquals('a double-clicked span leads to its line', 1,
    Editor.Carets[0].PosY);
  AssertEquals('and its column', 27, Editor.Carets[0].PosX);
  AssertTrue('the preview stays for Apply', Bar.ActiveWindow = Win);
  (Child('DiscardRenameButton') as TTySpeedButton).Click;
  AssertFalse('Discard cancels the rename',
    FForm.Controller.PendingRenameValid);
  FForm.Poll;
  AssertNull('the window goes on the poll tick',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
  AssertEquals('and nothing changed', RenameSourceLine, RenamedLine);
end;

procedure TMainFormOverlaysTests.ApplyFromThePreviewCommitsAndClosesIt;
begin
  OpenRefactorPreview;
  (Child('ApplyRenameButton') as TTySpeedButton).Click;
  AssertEquals('Apply commits', RenamedSourceLine, RenamedLine);
  AssertNotNull('the window outlives its own click',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
  FForm.Poll;
  AssertNull('after a poll, no Refactor Preview window exists',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
  AssertNull('nor its buttons',
    FindOwnedComponent(FForm, 'ApplyRenameButton'));
  AssertNull('nor its frame',
    FindOwnedComponent(FForm, 'RefactorPreviewFrame'));
  AssertNull('nor its tree',
    FindOwnedComponent(FForm, 'RefactorPreviewTree'));
  AssertTrue('the panel shows another page',
    Assigned((Child('BottomBar') as TTyToolWindowBar).ActiveWindow));
end;

procedure TMainFormOverlaysTests.ARefusedRenameKeepsTheBoxWithItsReason;
var
  Response: TTyLangResponse;
begin
  OpenRenameUnit;
  RenameTo('1x', []);
  AssertTrue('the box stays', RenamePopover.Showing);
  AssertFalse('nothing is asked', FForm.Controller.RenameRequestPending);
  AssertEquals('the controller gives its reason',
    'The replacement is not a valid Pascal identifier',
    FForm.Controller.PendingRenameReason);
  AssertEquals('and the box shows it', FForm.Controller.PendingRenameReason,
    StatusLabel.Caption);
  NameEdit.SelectAll;
  TypeInto(NameEdit, 'NewName');
  SendKeyTo(NameEdit, VK_RETURN);
  FForm.Poll;
  AssertTrue('a valid name is asked for',
    FForm.Controller.RenameRequestPending);
  Response := Default(TTyLangResponse);
  Response.Outcome := loUnknown;
  Response.Correlation := FForm.Controller.RenameRequestCorrelation;
  Response.Reason := 'the caret names nothing';
  FForm.Controller.HandleLanguageResponse(nil, lrkRename, Response);
  FForm.Poll;
  AssertTrue('a refused answer keeps the box', RenamePopover.Showing);
  AssertEquals('with the reason of the answer', 'the caret names nothing',
    StatusLabel.Caption);
  AssertEquals('and nothing changes', RenameSourceLine, RenamedLine);
end;

procedure TMainFormOverlaysTests.EscapeCancelsTheRename;
var
  Escaped: Int64;
  Revision: QWord;
begin
  OpenRenameUnit;
  RenameTo('NewName', []);
  Escaped := FForm.Controller.RenameRequestCorrelation;
  AssertTrue('Enter asks for the occurrences', Escaped > 0);
  SendKeyTo(NameEdit, VK_ESCAPE);
  FForm.Poll;
  AssertFalse('Escape closes the box', RenamePopover.Showing);
  AssertFalse('and cancels the rename', FForm.Controller.RenameRequestPending);
  AssertTrue('focus returns to the editor', FForm.ActiveControl = Editor);
  AnswerRename(Escaped);
  AssertEquals('a late answer changes nothing', RenameSourceLine, RenamedLine);
  AssertNull('and opens nothing',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
  RenameTo('Other', []);
  AssertTrue('the next rename waits: ' + StatusLabel.Caption,
    FForm.Controller.RenameRequestPending);
  Revision := FForm.Controller.PendingRenameRevision;
  StageRename(Escaped);
  AssertTrue('the escaped answer is not taken for the next one',
    FForm.Controller.RenameRequestPending);
  AssertEquals('so it shows nothing', Revision,
    FForm.Controller.PendingRenameRevision);
  RenameWindow.Perform(CM_DEACTIVATE, 0, 0);
  AssertFalse('a click outside closes the box', RenamePopover.Showing);
  AssertFalse('and cancels the rename', FForm.Controller.RenameRequestPending);
end;

procedure TMainFormOverlaysTests.NoRenameWindowOrMemoRemains;
const
  Gone: array[0..7] of string = ('RenameWin', 'RenameMemo', 'RenameBar',
    'RenameEdit', 'RenameButton', 'RenameActions', 'RenameCommitButton',
    'RenameCancelButton');
var
  Index: Integer;
begin
  for Index := 0 to High(Gone) do
    AssertNull(Gone[Index] + ' is gone',
      FindOwnedComponent(FForm, Gone[Index]));
  AssertNull('Refactor Preview exists only while a preview is pending',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
  AssertEquals('the memos', ExpectedMemoCount,
    CountOwnedComponents(FForm, TTyMemo));
end;

procedure TMainFormOverlaysTests.ARefactorPreviewStaysOutOfTheStoredLayout;
var
  Bar, SecondBar: TTyToolWindowBar;
  DefaultPages: Integer;
  Second: TMainForm;
begin
  Bar := Child('BottomBar') as TTyToolWindowBar;
  DefaultPages := Bar.WindowCount;
  OpenRefactorPreview;
  AssertEquals('the preview adds a page', DefaultPages + 1, Bar.WindowCount);
  Bar.ActiveWindow := Child('OutputWin') as TTyToolWindow;
  AssertEquals('a layout stored while it is open names no Refactor Preview',
    0, Pos('RefactorPreviewWin', FForm.Settings.ToolWindowLayout));
  (Child('DiscardRenameButton') as TTySpeedButton).Click;
  FForm.Poll;
  AssertTrue('closing it stores the layout: ' +
    FForm.Settings.ToolWindowLayout,
    Pos('bottomActive=OutputWin', FForm.Settings.ToolWindowLayout) > 0);
  AssertEquals('without it', 0,
    Pos('RefactorPreviewWin', FForm.Settings.ToolWindowLayout));
  FreeAndNil(FForm);
  Second := TQueuedTerminalMainForm.Create(nil);
  try
    SecondBar := FindOwnedComponent(Second, 'BottomBar') as TTyToolWindowBar;
    AssertEquals('the default panel pages come back', DefaultPages,
      SecondBar.WindowCount);
    AssertTrue('Output among them',
      (FindOwnedComponent(Second, 'OutputWin') as TControl).Parent =
      SecondBar);
    AssertNull('and no Refactor Preview',
      FindOwnedComponent(Second, 'RefactorPreviewWin'));
  finally
    Second.Free;
  end;
end;

procedure TMainFormOverlaysTests.EnterWithAnUnchangedNameClosesTheBox;
begin
  OpenRenameUnit;
  Press(VK_F2, []);
  AssertTrue('F2 opens the rename box', RenamePopover.Showing);
  AssertEquals('with the name as it is', 'OldName', NameEdit.Text);
  SendKeyTo(NameEdit, VK_RETURN);
  FForm.Poll;
  AssertFalse('Enter with the same name closes the box',
    RenamePopover.Showing);
  AssertFalse('without asking for occurrences',
    FForm.Controller.RenameRequestPending);
  AssertNull('or opening a preview',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
  AssertEquals('the text is as it was', RenameSourceLine, RenamedLine);
  AssertTrue('focus returns to the editor', FForm.ActiveControl = Editor);
end;

procedure TMainFormOverlaysTests.ARefusedCommitKeepsTheBoxWithItsReason;
var
  Edited: UnicodeString;
begin
  OpenRenameUnit;
  RenameTo('NewName', []);
  AssertTrue('Enter asks for the occurrences',
    FForm.Controller.RenameRequestPending);
  StageRename(FForm.Controller.RenameRequestCorrelation);
  AssertTrue('the answer builds an edit',
    FForm.Controller.PendingRenameValid);
  Edited := UnicodeString('unit renamed;'#10 + RenameSourceLine +
    ' '#10'end.'#10);
  FForm.Controller.Document.ReplaceText(Edited);
  FForm.Poll;
  AssertTrue('a refused commit keeps the box', RenamePopover.Showing);
  AssertEquals('with the reason of the commit',
    'The file changed since the edit was computed: ' +
    FForm.Controller.Document.Path, StatusLabel.Caption);
  AssertEquals('and nothing is applied', Edited,
    FForm.Controller.Document.Text);
  AssertNull('nor previewed',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
end;

procedure TMainFormOverlaysTests.ARefusedApplyReportsAndClosesThePreview;
var
  Edited: UnicodeString;
begin
  OpenRefactorPreview;
  AssertNotNull('the preview is open',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
  Edited := UnicodeString('unit renamed;'#10 + RenameSourceLine +
    ' '#10'end.'#10);
  FForm.Controller.Document.ReplaceText(Edited);
  FDialogs.Messages.Clear;
  (Child('ApplyRenameButton') as TTySpeedButton).Click;
  AssertEquals('the refusal is reported once', 1, FDialogs.Messages.Count);
  AssertEquals('with the reason of the commit',
    'The file changed since the edit was computed: ' +
    FForm.Controller.Document.Path, FDialogs.Messages[0]);
  AssertFalse('the rename is cancelled', FForm.Controller.PendingRenameValid);
  AssertEquals('nothing is applied', Edited, FForm.Controller.Document.Text);
  FForm.Poll;
  AssertNull('the window goes on the poll tick',
    FindOwnedComponent(FForm, 'RefactorPreviewWin'));
end;

procedure TMainFormOverlaysTests.ASpanInAMissingFileShowsNoLineAndLeadsNowhere;
var
  Missing, Path: string;
  Response: TTyLangResponse;
  Tree: TTyTreeView;
begin
  OpenRenameUnit;
  Missing := FRoot + 'missing.pas';
  WriteTestFile(Missing, 'const OldName = 2;'#10);
  RenameTo('NewName', [ssShift]);
  Path := FForm.Controller.Document.Path;
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.Correlation := FForm.Controller.RenameRequestCorrelation;
  Response.SearchedCount := 2;
  Response.AddItem('OldName', '', Path, 2, 7, 0);
  Response.Items[0].Length := 7;
  Response.AddItem('OldName', '', Missing, 1, 7, 0);
  Response.Items[1].Length := 7;
  FForm.Controller.HandleLanguageResponse(nil, lrkRename, Response);
  AssertTrue('the answer builds an edit', FForm.Controller.PendingRenameValid);
  AssertTrue('the second file goes before the preview shows',
    SysUtils.DeleteFile(Missing));
  FForm.Poll;
  Tree := Child('RefactorPreviewTree') as TTyTreeView;
  AssertEquals('two files and their spans', 4, Tree.Items.Count);
  AssertEquals('a span of the missing file shows no line',
    '?: OldName -> NewName', Tree.Items[3].Text);
  Editor.DoCaretSingle(0, 0);
  Tree.OnNodeDblClick(Tree, Tree.Items[3].Node);
  AssertEquals('a double-click on it goes nowhere', Path,
    FForm.Controller.Document.Path);
  AssertEquals('and leaves the caret', 0, Editor.Carets[0].PosY);
  AssertEquals('where it was', 0, Editor.Carets[0].PosX);
end;

procedure TMainFormOverlaysTests.ARefusalWithoutAReasonStillSaysSo;
begin
  OpenRenameUnit;
  Press(VK_F2, []);
  AssertTrue('F2 opens the rename box', RenamePopover.Showing);
  TypeInto(NameEdit, 'NewName');
  while FForm.Controller.Documents.Count > 0 do
    AssertTrue('a document closes',
      FForm.Controller.CloseDocument(FForm.Controller.Documents.Count - 1));
  SendKeyTo(NameEdit, VK_RETURN);
  FForm.Poll;
  AssertFalse('without a Document nothing is asked',
    FForm.Controller.RenameRequestPending);
  AssertEquals('the controller gives no reason', '',
    FForm.Controller.PendingRenameReason);
  AssertEquals('the box still says the rename was refused',
    'The rename was refused.', StatusLabel.Caption);
end;

function TMainFormOverlaysTests.NotificationsWindow: TCustomForm;
var
  Frame: TTyNotificationsFrame;
begin
  AssertTrue('the notification list is showing', FForm.NotificationsShowing);
  Frame := Child('NotificationsFrame') as TTyNotificationsFrame;
  Result := GetParentForm(Frame.NotificationsList);
  AssertTrue('the notification list is a window of its own',
    Assigned(Result) and (Result <> FForm));
end;

function TMainFormOverlaysTests.BellPanelIndex: Integer;
begin
  Result := (Child('StatusBarControl') as TTyStatusBar).Panels.Count - 1;
end;

function TMainFormOverlaysTests.BellX: Integer;
var
  Bar: TTyStatusBar;
  Cell: TRect;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  FForm.Poll;
  Bar.Width := Bar.Parent.ClientWidth;
  Cell := Bar.PanelRect(BellPanelIndex);
  AssertFalse('the bell panel has a cell', IsRectEmpty(Cell));
  Result := (Cell.Left + Cell.Right) div 2;
end;

procedure TMainFormOverlaysTests.TheBellShowsTheActiveCount;
var
  Bar: TTyStatusBar;
  FirstId: string;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  FForm.Poll;
  AssertEquals('a quiet bell shows no count', '',
    Bar.Panels[BellPanelIndex].Text);
  AssertEquals('and is a plain bell', 'bell', FForm.BellIconForTest);
  AssertTrue('the bell is drawn by the application',
    Bar.Panels[BellPanelIndex].Style = psOwnerDraw);
  FirstId := FForm.Notifications.Notify(ntAlert, 'One', 'a', 'test');
  FForm.Notifications.Notify(ntDecision, 'Two', 'b', 'test');
  FForm.Poll;
  AssertEquals('two active notifications count two', '2',
    Bar.Panels[BellPanelIndex].Text);
  AssertEquals('and the bell has a dot', 'bell-dot', FForm.BellIconForTest);
  FForm.Notifications.Acknowledge(FirstId);
  FForm.Poll;
  AssertEquals('an acknowledged one stops counting', '1',
    Bar.Panels[BellPanelIndex].Text);
  AssertEquals('one still has the dot', 'bell-dot', FForm.BellIconForTest);
  FForm.Notifications.Acknowledge(
    FForm.Notifications.ListNotifications[0].Id);
  FForm.Poll;
  AssertEquals('none left shows no count', '',
    Bar.Panels[BellPanelIndex].Text);
  AssertEquals('and the dot goes', 'bell', FForm.BellIconForTest);
end;

procedure TMainFormOverlaysTests.NoNotificationsHostRemains;
begin
  AssertNull('the old host panel is gone',
    FForm.FindComponent('NotificationsHost'));
  AssertTrue('the list is an advanced list box in the notifications frame',
    Child('NotificationsList') is TTyAdvancedListBox);
  AssertTrue('and it is not on the code host',
    (Child('NotificationsList') as TTyAdvancedListBox).Parent <>
      Child('CodeHost'));
end;

procedure TMainFormOverlaysTests.AClickOnTheBellThatClosesTheListDoesNotReopenIt;
var
  Bar: TTyStatusBar;
  X, Y: Integer;
begin
  ShowForm;
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Y := Bar.Height div 2;
  FForm.Notifications.Notify(ntAlert, 'One', 'a', 'test');
  FForm.Poll;
  X := BellX;
  ClickAt(Bar, X, Y);
  AssertTrue('a click on the bell opens the list', FForm.NotificationsShowing);
  try
    PointAt(Bar, X, Y);
    NotificationsWindow.Perform(CM_DEACTIVATE, 0, 0);
    AssertTrue('a press on the bell leaves the list to it',
      FForm.NotificationsShowing);
    ClickAt(Bar, X, Y);
    AssertFalse('the press that closed it does not reopen it',
      FForm.NotificationsShowing);
    ClickAt(Bar, X, Y);
    AssertTrue('the next click opens it', FForm.NotificationsShowing);
    PointAt(FForm.CommandCenterButton, FForm.CommandCenterButton.Width div 2,
      FForm.CommandCenterButton.Height div 2);
    NotificationsWindow.Perform(CM_DEACTIVATE, 0, 0);
    AssertFalse('losing activation to a click off the bar closes it',
      FForm.NotificationsShowing);
  finally
    RestoreCursor;
  end;
end;

procedure TMainFormOverlaysTests.TheBellAndTheIndicatorLandOnTheirOwnPanels;
var
  Bar: TTyStatusBar;
  Indicator: TTyActivityIndicator;
  Panel, X, Y: Integer;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Indicator := Child('StatusIndicator') as TTyActivityIndicator;
  Y := Bar.Height div 2;
  FForm.Notifications.Notify(ntAlert, 'One', 'a', 'test');
  FForm.Operations.StartOperation('build', 'Build', 'demo');
  FForm.Poll;
  AssertTrue('the indicator shows', Indicator.Visible);
  X := Indicator.Left + Indicator.Width div 2;
  Panel := Bar.PanelAtPos(X, Y);
  AssertTrue('the indicator sits on a panel', Panel >= 0);
  AssertTrue('the panel owns the indicator',
    Bar.Panels[Panel].Control = Indicator);
  AssertTrue('and it is the operations panel: ' + Bar.Panels[Panel].Text,
    Pos('operation', Bar.Panels[Panel].Text) > 0);
  AssertTrue('the bell is to the right of it', BellPanelIndex > Panel);
  AssertEquals('the bell panel holds the count', '1',
    Bar.Panels[BellPanelIndex].Text);
  ClickAt(Bar, BellX, Y);
  AssertTrue('a click on the bell opens the notifications and no other list',
    FForm.NotificationsShowing and not FForm.QuickPickShowing);
  FForm.CloseNotifications;
  ClickAt(Bar, Bar.PanelRect(Panel).Right - 4, Y);
  AssertTrue('a click on the operations panel opens the operations list',
    FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplOperations));
  AssertFalse('and not the notifications', FForm.NotificationsShowing);
end;

procedure TMainFormOverlaysTests.ShowNotificationsIsACommand;
begin
  FForm.Notifications.Notify(ntAlert, 'One', 'a', 'test');
  FForm.OpenQuickPick(qplCommands);
  FForm.InvokeQuickPickItemForTest('workbench.notifications');
  FForm.Poll;
  AssertTrue('the command opens the list', FForm.NotificationsShowing);
  AssertEquals('it lists the notification', 1,
    Length(FForm.NotificationTitlesForTest));
end;

procedure TMainFormOverlaysTests.EscapeFromTheBellListReturnsToTheTerminal;
var
  Terminal: TWinControl;
begin
  Terminal := ShowTerminalBesideAUnit;
  FForm.Notifications.Notify(ntAlert, 'One', 'a', 'test');
  FForm.OpenNotifications;
  SendKeyTo((Child('NotificationsFrame') as TTyNotificationsFrame)
    .NotificationsList, VK_ESCAPE);
  AssertFalse('Escape closes the list', FForm.NotificationsShowing);
  AssertTrue('and focus returns to the terminal',
    FForm.ActiveControl = Terminal);
end;

procedure TMainFormOverlaysTests.EscapeFromTheBellListReturnsToTheSearchBox;
var
  Search: TWinControl;
begin
  Search := ShowSearchBesideAUnit;
  FForm.Notifications.Notify(ntAlert, 'One', 'a', 'test');
  FForm.OpenNotifications;
  SendKeyTo((Child('NotificationsFrame') as TTyNotificationsFrame)
    .NotificationsList, VK_ESCAPE);
  AssertFalse('Escape closes the list', FForm.NotificationsShowing);
  AssertTrue('and focus returns to the search box',
    FForm.ActiveControl = Search);
end;

function TMainFormOverlaysTests.ChangeBar: TTyChangeBarFrame;
begin
  Result := Child('ChangeBar') as TTyChangeBarFrame;
end;

function TMainFormOverlaysTests.OpenChangeUnit(const AName,
  AText: string): string;
begin
  Result := FRoot + AName;
  WriteTestFile(Result, AText);
  AssertTrue('the unit opens', FForm.OpenDocument(Result));
  FForm.Poll;
  AssertFalse('an untouched file shows no bar', ChangeBar.Visible);
end;

procedure TMainFormOverlaysTests.WriteBehind(const APath, AText: string);
begin
  WriteTestFile(APath, AText);
end;

procedure TMainFormOverlaysTests.ClickAndPoll(AAction: TTyAlertAction);
begin
  AssertTrue('the action shows', AAction.Visible);
  AssertTrue('the bar hears its actions',
    Assigned(ChangeBar.ChangeAlert.OnAction));
  ChangeBar.ChangeAlert.OnAction(ChangeBar.ChangeAlert, AAction);
  FForm.Poll;
end;

procedure TMainFormOverlaysTests.TheBarAppearsAboveTheEditor;
var
  Path: string;
begin
  Path := OpenChangeUnit('changed.pas', 'unit changed;'#10'end.'#10);
  WriteBehind(Path, 'unit changed;'#10'{ new }'#10'end.'#10);
  FForm.Poll;
  AssertTrue('the bar shows', ChangeBar.Visible);
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  FForm.Poll;
  AssertTrue('above the editor: ' + IntToStr(ChangeBar.Top) + ' and ' +
    IntToStr(Editor.Top),
    ChangeBar.Top < Editor.Top);
  AssertEquals('it is 32 high', 32, ChangeBar.Height);
  AssertTrue('a clean document can be reloaded',
    ChangeBar.ReloadAction.Visible);
  AssertEquals('with a plain caption', 'Reload', ChangeBar.ReloadAction.Caption);
  AssertFalse('and not merged', ChangeBar.MergeAction.Visible);
  AssertTrue('and kept', ChangeBar.KeepAction.Visible);
  AssertEquals('it warns', Ord(atWarning), Ord(ChangeBar.ChangeAlert.AlertType));
  AssertEquals('it names the file', 'changed.pas changed on disk.',
    ChangeBar.ChangeAlert.Message);
end;

procedure TMainFormOverlaysTests.ReloadFromTheBarLoadsTheDiskText;
var
  Path: string;
begin
  Path := OpenChangeUnit('changed.pas', 'unit changed;'#10'end.'#10);
  WriteBehind(Path, 'unit changed;'#10'{ new }'#10'end.'#10);
  FForm.Poll;
  ClickAndPoll(ChangeBar.ReloadAction);
  AssertEquals('the editor shows the disk text', '{ new }',
    string(Editor.Strings.Lines[1]));
  AssertFalse('the bar goes', ChangeBar.Visible);
  AssertFalse('the document is clean', FForm.Controller.Document.Modified);
end;

procedure TMainFormOverlaysTests.AClickOnTheBarsReloadReloads;
var
  Alert: TControl;
  Path: string;
  Reload: TRect;
begin
  ShowForm;
  Path := OpenChangeUnit('clicked.pas', 'unit clicked;'#10'end.'#10);
  WriteBehind(Path, 'unit clicked;'#10'{ new }'#10'end.'#10);
  FForm.Poll;
  Application.ProcessMessages;
  AssertTrue('the bar shows', ChangeBar.Visible);
  Alert := ChangeBar.ChangeAlert;
  Reload := ChangeBar.ChangeAlert.ActionRect(ChangeBar.ReloadAction.Index);
  AssertFalse('reload has a place on the bar', IsRectEmpty(Reload));
  ClickAt(ChangeBar, Alert.Left + (Reload.Left + Reload.Right) div 2,
    Alert.Top + (Reload.Top + Reload.Bottom) div 2);
  FForm.Poll;
  AssertEquals('the editor shows the disk text', '{ new }',
    string(Editor.Strings.Lines[1]));
  AssertFalse('the bar goes', ChangeBar.Visible);
end;

procedure TMainFormOverlaysTests.ReloadFromTheBarKeepsTheCaretAndTheTopLine;
var
  Body, Path: string;
  Index: Integer;
begin
  ShowForm;
  Body := '';
  for Index := 1 to 120 do
    Body := Body + 'line ' + IntToStr(Index) + #10;
  Path := OpenChangeUnit('tall.pas', Body);
  Application.ProcessMessages;
  Editor.DoCaretSingle(3, 80);
  Editor.LineTop := 60;
  Application.ProcessMessages;
  AssertEquals('the editor scrolled', 60, Editor.LineTop);
  WriteBehind(Path, 'changed' + #10 + Copy(Body, Pos(#10, Body) + 1,
    Length(Body)));
  FForm.Poll;
  ClickAndPoll(ChangeBar.ReloadAction);
  AssertEquals('the editor shows the disk text', 'changed',
    string(Editor.Strings.Lines[0]));
  AssertEquals('the caret stays on its line', 80, Editor.Carets[0].PosY);
  AssertEquals('and in its column', 3, Editor.Carets[0].PosX);
  AssertEquals('the top line stays', 60, Editor.LineTop);
  WriteBehind(Path, 'one'#10'two'#10'three'#10);
  FForm.Poll;
  ClickAndPoll(ChangeBar.ReloadAction);
  AssertEquals('the editor shows the shorter text', 'one',
    string(Editor.Strings.Lines[0]));
  AssertEquals('the caret moves up to the last line',
    Editor.Strings.Count - 1, Editor.Carets[0].PosY);
  AssertTrue('the top line is a line of the text',
    Editor.LineTop < Editor.Strings.Count);
end;

procedure TMainFormOverlaysTests.FocusTerminal;
begin
  FForm.ActiveControl := Child('TerminalControl') as TWinControl;
  AssertTrue('the terminal is the form''s active control',
    FForm.ActiveControl = Child('TerminalControl'));
  FDataSink := '';
  TTyTerminalView(Child('TerminalControl')).OnData := @CollectData;
end;

procedure TMainFormOverlaysTests.CtrlSpaceAndCtrlJInTheTerminalReachTheShell;
var
  Terminal: TWinControl;
begin
  OpenUnitWithPrefix('F');
  FocusTerminal;
  Terminal := Child('TerminalControl') as TWinControl;
  SendChordTo(Terminal, VK_SPACE, [ssCtrl]);
  SendChordTo(Terminal, VK_J, [ssCtrl]);
  AssertEquals('Ctrl+Space and Ctrl+J reach the shell as NUL and LF',
    #0#10, string(FDataSink));
  Answer;
  AssertEquals('no completion was requested', 0,
    Length(FForm.CompletionRowsForTest));
end;

procedure TMainFormOverlaysTests.TheTerminalKeepsEditorOnlyKeysForTheShell;
var
  Before: Integer;
  Terminal: TWinControl;
begin
  OpenUnitWithPrefix('F');
  Before := FForm.Controller.Documents.Count;
  FocusTerminal;
  Terminal := Child('TerminalControl') as TWinControl;
  SendChordTo(Terminal, VK_F4, [ssCtrl]);
  AssertEquals('Ctrl+F4 closes no tab', Before,
    FForm.Controller.Documents.Count);
  AssertTrue('Ctrl+F4 reaches the shell', FDataSink <> '');
end;

procedure TMainFormOverlaysTests.ThePassedChordIsNotSwallowedWithoutTheKeyPreview;
var
  Saved: Boolean;
  Terminal: TWinControl;
begin
  Terminal := Child('TerminalControl') as TWinControl;
  FocusTerminal;
  Saved := FForm.KeyPreview;
  FForm.KeyPreview := False;
  try
    SendChordTo(Terminal, VK_B, [ssCtrl]);
    AssertEquals('the terminal sent a passed chord to no shell', '',
      string(FDataSink));
    SendChordTo(Terminal, VK_C, [ssCtrl]);
    AssertEquals('while an unpassed chord is still sent', #3,
      string(FDataSink));
  finally
    FForm.KeyPreview := Saved;
  end;
end;

procedure TMainFormOverlaysTests.CtrlTabInTheTerminalSwitchesTheEditorTab;
var
  Strip: TTyTabSet;
  Terminal: TWinControl;
begin
  OpenChangeUnit('first.pas', 'unit first;'#10'end.'#10);
  OpenChangeUnit('second.pas', 'unit second;'#10'end.'#10);
  Strip := Child('DocumentTabs') as TTyTabSet;
  AssertEquals('the second tab is active', 1, Strip.TabIndex);
  FocusTerminal;
  Terminal := Child('TerminalControl') as TWinControl;
  SendChordTo(Terminal, VK_TAB, [ssCtrl]);
  AssertEquals('Ctrl+Tab in the terminal switches the editor tab', 0,
    Strip.TabIndex);
  AssertEquals('and the shell saw nothing', '', string(FDataSink));
end;

procedure TMainFormOverlaysTests.CtrlShiftPInTheTerminalOpensTheCommandCenter;
var
  Terminal: TWinControl;
begin
  Terminal := Child('TerminalControl') as TWinControl;
  FocusTerminal;
  AssertFalse('the quick pick starts closed', FForm.QuickPickShowing);
  SendChordTo(Terminal, VK_P, [ssCtrl, ssShift]);
  AssertTrue('Ctrl+Shift+P typed in the terminal shows the command center',
    FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.CtrlBInTheTerminalTogglesTheSideBar;
var
  Before: Boolean;
  Terminal: TWinControl;
begin
  Terminal := Child('TerminalControl') as TWinControl;
  FocusTerminal;
  Before := (Child('LeftBar') as TTyToolWindowBar).Collapsed;
  SendChordTo(Terminal, VK_B, [ssCtrl]);
  AssertTrue('Ctrl+B typed in the terminal toggles the side bar',
    Before <> (Child('LeftBar') as TTyToolWindowBar).Collapsed);
end;

procedure TMainFormOverlaysTests.CtrlCInTheTerminalGoesToTheShell;
var
  Terminal: TWinControl;
begin
  Terminal := Child('TerminalControl') as TWinControl;
  FocusTerminal;
  SendChordTo(Terminal, VK_C, [ssCtrl]);
  AssertEquals('Ctrl+C reaches the shell as ETX', #3, string(FDataSink));
  AssertFalse('and opens no quick pick', FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.TheTerminalPassesTheWorkbenchChordsToTheForm;
var
  Pass: Boolean;
  Terminal: TTyTerminalView;
begin
  Terminal := Child('TerminalControl') as TTyTerminalView;
  AssertTrue('the terminal asks the form before it swallows a key',
    Assigned(Terminal.OnShortcutQuery));
  Pass := False;
  Terminal.OnShortcutQuery(Terminal, VK_P, [ssCtrl, ssShift], Pass);
  AssertTrue('Ctrl+Shift+P is handed to the form', Pass);
  Pass := True;
  Terminal.OnShortcutQuery(Terminal, VK_C, [ssCtrl], Pass);
  AssertFalse('Ctrl+C is not', Pass);
end;

procedure TMainFormOverlaysTests.TheBarFollowsTheActiveTab;
var
  First, Second: string;
  Strip: TTyTabSet;
begin
  First := OpenChangeUnit('first.pas', 'unit first;'#10'end.'#10);
  Second := OpenChangeUnit('second.pas', 'unit second;'#10'end.'#10);
  Strip := Child('DocumentTabs') as TTyTabSet;
  AssertEquals('the second tab is active', 1, Strip.TabIndex);
  WriteBehind(First, 'unit first;'#10'{ new }'#10'end.'#10);
  FForm.Poll;
  AssertFalse('a change behind another tab shows no bar', ChangeBar.Visible);
  Strip.TabIndex := 0;
  FForm.Poll;
  AssertTrue('its own tab shows the bar', ChangeBar.Visible);
  Strip.TabIndex := 1;
  FForm.Poll;
  AssertFalse('leaving the tab hides the bar', ChangeBar.Visible);
  Strip.TabIndex := 0;
  FForm.Poll;
  AssertTrue('coming back shows it again', ChangeBar.Visible);
  FForm.EditorTabs.OpenWelcome;
  FForm.RefreshDocumentStrip;
  FForm.Poll;
  AssertFalse('the Welcome tab shows no bar', ChangeBar.Visible);
end;

procedure TMainFormOverlaysTests.NoReconcileMemoRemains;
begin
  AssertNull('the reconcile memo is gone',
    FindOwnedComponent(FForm, 'ReconcileMemo'));
  AssertNull('and its host', FindOwnedComponent(FForm, 'ReconcileHost'));
  AssertEquals('the memos', ExpectedMemoCount,
    CountOwnedComponents(FForm, TTyMemo));
end;

procedure TMainFormOverlaysTests.AMergeableChangeOffersMerge;
var
  Path: string;
  Merge, Reload, Keep: TRect;
begin
  Path := OpenChangeUnit('merge.pas',
    'one'#10'two'#10'three'#10'four'#10'five'#10);
  FForm.Controller.CommitActiveViewEdit(FForm.Controller.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
  WriteBehind(Path, 'one'#10'two'#10'three'#10'FOUR'#10'five'#10);
  FForm.Poll;
  AssertTrue('the bar shows', ChangeBar.Visible);
  AssertTrue('merge is offered', ChangeBar.MergeAction.Visible);
  AssertEquals('as Merge', 'Merge', ChangeBar.MergeAction.Caption);
  AssertTrue('reload is offered', ChangeBar.ReloadAction.Visible);
  AssertEquals('reload says it discards', 'Discard and Reload',
    ChangeBar.ReloadAction.Caption);
  AssertTrue('keep is offered', ChangeBar.KeepAction.Visible);
  AssertEquals('as Keep Mine', 'Keep Mine', ChangeBar.KeepAction.Caption);
  ChangeBar.Width := 640;
  ChangeBar.ReAlign;
  Merge := ChangeBar.ChangeAlert.ActionRect(ChangeBar.MergeAction.Index);
  Reload := ChangeBar.ChangeAlert.ActionRect(ChangeBar.ReloadAction.Index);
  Keep := ChangeBar.ChangeAlert.ActionRect(ChangeBar.KeepAction.Index);
  AssertTrue('the actions run Merge, Reload, Keep from the left: ' +
    IntToStr(Merge.Left) + ', ' + IntToStr(Reload.Left) + ', ' +
    IntToStr(Keep.Left), not IsRectEmpty(Merge) and
    (Merge.Left < Reload.Left) and (Reload.Left < Keep.Left));
  AssertTrue('the message keeps room beside them',
    Merge.Left > ChangeBar.ChangeAlert.TyAlertIconRect.Right);
  AssertEquals('it warns', Ord(atWarning), Ord(ChangeBar.ChangeAlert.AlertType));
  AssertEquals('it says the edits do not overlap',
    'merge.pas changed on disk. Your edits do not overlap the changes.',
    ChangeBar.ChangeAlert.Message);
end;

procedure TMainFormOverlaysTests.MergeIsDrawnAsTheRecommendedAction;
var
  Path: string;
  Merge, Reload: TRect;
  Bitmap: Graphics.TBitmap;
  Middle: Integer;
  Bar, MergeEdge, ReloadEdge: TColor;
begin
  ShowForm;
  Path := OpenChangeUnit('primary.pas',
    'one'#10'two'#10'three'#10'four'#10'five'#10);
  FForm.Controller.CommitActiveViewEdit(FForm.Controller.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
  WriteBehind(Path, 'one'#10'two'#10'three'#10'FOUR'#10'five'#10);
  FForm.Poll;
  AssertTrue('merge is offered', ChangeBar.MergeAction.Visible);
  AssertEquals('Merge is the recommended choice', 'primary',
    ChangeBar.MergeAction.StyleClass);
  AssertEquals('Reload is a plain action', '',
    ChangeBar.ReloadAction.StyleClass);
  ChangeBar.Width := 640;
  ChangeBar.ReAlign;
  Merge := ChangeBar.ChangeAlert.ActionRect(ChangeBar.MergeAction.Index);
  Reload := ChangeBar.ChangeAlert.ActionRect(ChangeBar.ReloadAction.Index);
  Types.OffsetRect(Merge, ChangeBar.ChangeAlert.Left, ChangeBar.ChangeAlert.Top);
  Types.OffsetRect(Reload, ChangeBar.ChangeAlert.Left,
    ChangeBar.ChangeAlert.Top);
  Middle := (Merge.Top + Merge.Bottom) div 2;
  Bitmap := Graphics.TBitmap.Create;
  try
    Bitmap.SetSize(ChangeBar.Width, ChangeBar.Height);
    ChangeBar.PaintTo(Bitmap.Canvas, 0, 0);
    MergeEdge := Bitmap.Canvas.Pixels[Merge.Left, Middle];
    ReloadEdge := Bitmap.Canvas.Pixels[Reload.Left, Middle];
    Bar := Bitmap.Canvas.Pixels[Reload.Left - 2, Middle];
  finally
    Bitmap.Free;
  end;
  AssertEquals('a plain action draws no frame', IntToHex(Bar, 6),
    IntToHex(ReloadEdge, 6));
  AssertTrue('Merge draws one: ' + IntToHex(MergeEdge, 6),
    MergeEdge <> Bar);
end;

procedure TMainFormOverlaysTests.AConflictOffersNoMergeAndNamesTheLine;
var
  Path: string;
begin
  Path := OpenChangeUnit('clash.pas', 'one'#10'two'#10'three'#10);
  FForm.Controller.CommitActiveViewEdit(FForm.Controller.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10));
  WriteBehind(Path, 'one'#10'DEUX!'#10'three'#10);
  FForm.Poll;
  AssertTrue('the bar shows', ChangeBar.Visible);
  AssertFalse('merge is not offered', ChangeBar.MergeAction.Visible);
  AssertTrue('reload is offered', ChangeBar.ReloadAction.Visible);
  AssertEquals('reload says it discards', 'Discard and Reload',
    ChangeBar.ReloadAction.Caption);
  AssertEquals('it is an error', Ord(atError),
    Ord(ChangeBar.ChangeAlert.AlertType));
  AssertEquals('it names the line',
    'clash.pas changed on disk and conflicts with your edits at line 2.',
    ChangeBar.ChangeAlert.Message);
end;

procedure TMainFormOverlaysTests.ADeletedFileOffersOnlyKeepMine;
var
  Path: string;
begin
  Path := OpenChangeUnit('gone.pas', 'unit gone;'#10'end.'#10);
  AssertTrue('the file goes', SysUtils.DeleteFile(Path));
  FForm.Poll;
  AssertTrue('the bar shows', ChangeBar.Visible);
  AssertFalse('there is nothing to reload', ChangeBar.ReloadAction.Visible);
  AssertFalse('or merge', ChangeBar.MergeAction.Visible);
  AssertTrue('keep is offered', ChangeBar.KeepAction.Visible);
  AssertEquals('it is an error', Ord(atError),
    Ord(ChangeBar.ChangeAlert.AlertType));
  AssertEquals('it says so', 'gone.pas was deleted on disk.',
    ChangeBar.ChangeAlert.Message);
end;

procedure TMainFormOverlaysTests.KeepMineFromTheBarHidesItUntilTheFileChanges;
var
  Path: string;
begin
  Path := OpenChangeUnit('kept.pas', 'unit kept;'#10'end.'#10);
  WriteBehind(Path, 'unit kept;'#10'{ one }'#10'end.'#10);
  FForm.Poll;
  ClickAndPoll(ChangeBar.KeepAction);
  AssertFalse('keeping hides the bar', ChangeBar.Visible);
  FForm.Poll;
  AssertFalse('it stays hidden', ChangeBar.Visible);
  WriteBehind(Path, 'unit kept;'#10'{ one and two }'#10'end.'#10);
  FForm.Poll;
  AssertTrue('a new change shows it again', ChangeBar.Visible);
end;

procedure TMainFormOverlaysTests.MergeFromTheBarSavesBothSides;
var
  Path: string;
begin
  Path := OpenChangeUnit('merge.pas',
    'one'#10'two'#10'three'#10'four'#10'five'#10);
  FForm.Controller.CommitActiveViewEdit(FForm.Controller.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
  WriteBehind(Path, 'one'#10'two'#10'three'#10'FOUR'#10'five'#10);
  FForm.Poll;
  ClickAndPoll(ChangeBar.MergeAction);
  AssertFalse('the bar goes', ChangeBar.Visible);
  AssertTrue('both sides are on disk',
    ReadTestFile(Path) = 'one'#10'TWO'#10'three'#10'FOUR'#10'five'#10);
  AssertEquals('the editor shows both', 'FOUR', string(Editor.Strings.Lines[3]));
end;

procedure TMainFormOverlaysTests.MergeFromTheBarKeepsTheCaretLine;
var
  Path: string;
begin
  Path := OpenChangeUnit('merge.pas',
    'one'#10'two'#10'three'#10'four'#10'five'#10);
  FForm.Controller.CommitActiveViewEdit(FForm.Controller.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
  Editor.DoCaretSingle(2, 3);
  WriteBehind(Path, 'one'#10'two'#10'three'#10'FOUR'#10'five'#10);
  FForm.Poll;
  ClickAndPoll(ChangeBar.MergeAction);
  AssertEquals('the editor shows both', 'FOUR', string(Editor.Strings.Lines[3]));
  AssertEquals('the caret stays on its line', 3, Editor.Carets[0].PosY);
  AssertEquals('and in its column', 2, Editor.Carets[0].PosX);
end;

function TMainFormOverlaysTests.CommandDetail(const AId: string): string;
var
  Details: TStringArray;
begin
  FForm.FilterCommandCenter(AId);
  Details := FForm.QuickPickDetailsForTest;
  AssertEquals('one row is the command ' + AId, 1, Length(Details));
  Result := Details[0];
  FForm.CloseCommandCenter;
end;

function TMainFormOverlaysTests.CommandTitle(const AId: string): string;
var
  Titles: TStringArray;
begin
  FForm.FilterCommandCenter(AId);
  Titles := FForm.QuickPickTitlesForTest;
  AssertEquals('one row is the command ' + AId, 1, Length(Titles));
  Result := Titles[0];
  FForm.CloseCommandCenter;
end;

procedure TMainFormOverlaysTests.RunCommand(const AId: string);
begin
  FForm.FilterCommandCenter(AId);
  FForm.InvokeQuickPickItemForTest(AId);
  FForm.Poll;
end;

procedure TMainFormOverlaysTests.EveryChangeBarActionIsACommand;
var
  Path: string;
begin
  Path := OpenChangeUnit('merge.pas',
    'one'#10'two'#10'three'#10'four'#10'five'#10);
  AssertEquals('with no bar there is nothing to reload',
    'File - ' + ReloadFromDiskUnavailable,
    CommandDetail('workbench.reloadfromdisk'));
  AssertEquals('or to keep', 'File - ' + KeepMineUnavailable,
    CommandDetail('workbench.keepmine'));
  AssertEquals('or to merge', 'File - ' + MergeFromDiskUnavailable,
    CommandDetail('workbench.mergefromdisk'));
  FForm.Controller.CommitActiveViewEdit(FForm.Controller.ActiveViewId(0),
    UnicodeString('one'#10'TWO'#10'three'#10'four'#10'five'#10));
  WriteBehind(Path, 'one'#10'two'#10'three'#10'FOUR'#10'five'#10);
  FForm.Poll;
  AssertTrue('the bar offers a merge', ChangeBar.Visible);
  AssertEquals('so Merge Changes from Disk is available', 'File',
    CommandDetail('workbench.mergefromdisk'));
  AssertEquals('and Reload from Disk', 'File',
    CommandDetail('workbench.reloadfromdisk'));
  AssertEquals('and Keep Mine', 'File', CommandDetail('workbench.keepmine'));
  RunCommand('workbench.mergefromdisk');
  AssertFalse('the merge command takes the bar away', ChangeBar.Visible);
  AssertTrue('and puts both sides on disk',
    ReadTestFile(Path) = 'one'#10'TWO'#10'three'#10'FOUR'#10'five'#10);
  WriteBehind(Path, 'one'#10'TWO'#10'three'#10'FOUR'#10'5'#10);
  FForm.Poll;
  AssertTrue('a change to a clean file shows the bar', ChangeBar.Visible);
  AssertEquals('with no merge to offer', 'File - ' + MergeFromDiskUnavailable,
    CommandDetail('workbench.mergefromdisk'));
  RunCommand('workbench.keepmine');
  AssertFalse('the keep command hides the bar', ChangeBar.Visible);
  WriteBehind(Path, 'one'#10'TWO'#10'three'#10'FOUR'#10'five and six'#10);
  FForm.Poll;
  AssertTrue('a new change shows it again', ChangeBar.Visible);
  RunCommand('workbench.reloadfromdisk');
  AssertFalse('the reload command takes the bar away', ChangeBar.Visible);
  AssertEquals('and the editor shows the disk text', 'five and six',
    string(Editor.Strings.Lines[4]));
end;

procedure TMainFormOverlaysTests.ReloadFromDiskOnAModifiedFileSaysItDiscards;
var
  Path: string;
begin
  Path := OpenChangeUnit('edited.pas', 'unit edited;'#10'end.'#10);
  FForm.Controller.CommitActiveViewEdit(FForm.Controller.ActiveViewId(0),
    UnicodeString('unit edited;'#10'{ mine }'#10'end.'#10));
  WriteBehind(Path, 'unit edited;'#10'{ theirs, and longer }'#10'end.'#10);
  FForm.Poll;
  AssertTrue('the edited file is modified', FForm.Controller.Document.Modified);
  AssertEquals('the bar says a reload discards it', 'Discard and Reload',
    ChangeBar.ReloadAction.Caption);
  AssertEquals('and so does the command', 'Discard and Reload from Disk',
    CommandTitle('workbench.reloadfromdisk'));
  RunCommand('workbench.reloadfromdisk');
  AssertEquals('the edits are gone', '{ theirs, and longer }',
    string(Editor.Strings.Lines[1]));
  AssertFalse('and the file is clean', FForm.Controller.Document.Modified);
  AssertEquals('with nothing to discard the command is plain again',
    'Reload from Disk', CommandTitle('workbench.reloadfromdisk'));
end;

procedure TMainFormOverlaysTests.AnIdlePollLeavesTheBarAlone;
var
  Path: string;
  Reads: Integer;
begin
  Path := OpenChangeUnit('idle.pas', 'unit idle;'#10'end.'#10);
  WriteBehind(Path, 'unit idle;'#10'{ new }'#10'end.'#10);
  FForm.Poll;
  Reads := FForm.Controller.ExternalChangeReadCountForTest;
  FForm.Poll;
  FForm.Poll;
  AssertTrue('the bar stays', ChangeBar.Visible);
  AssertEquals('and the disk is not read again', Reads,
    FForm.Controller.ExternalChangeReadCountForTest);
end;

procedure TMainFormOverlaysTests.AReopenedFileShowsNoStaleBar;
var
  Path: string;
begin
  Path := OpenChangeUnit('reopen.pas', 'unit reopen;'#10'end.'#10);
  WriteBehind(Path, 'unit reopen;'#10'{ new }'#10'end.'#10);
  FForm.Poll;
  AssertTrue('the bar shows', ChangeBar.Visible);
  AssertTrue('the tab closes', FForm.CloseTab(0));
  FForm.Poll;
  AssertTrue('the file opens again', FForm.OpenDocument(Path));
  FForm.Poll;
  AssertFalse('a freshly loaded file shows no bar', ChangeBar.Visible);
end;

initialization
  RegisterTest(TMainFormOverlaysTests);
end.
