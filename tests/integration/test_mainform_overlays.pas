unit test_mainform_overlays;

{$mode objfpc}{$H+}

interface

uses
  Windows, Classes, SysUtils, Controls, Forms, fpcunit, testregistry,
  ATSynEdit, ATSynEdit_Commands, LCLType,
  tyControls.ListView, tyControls.Edit, tyControls.StatusBar,
  tyControls.ActivityIndicator, tyControls.ToolWindows,
  tyfpcode.app.controller, tyfpcode.app.operations, tyfpcode.app.notifications, tyfpcode.ui.layout,
  tyfpcode.app.quickpick, tyfpcode.core.process,
  tyfpcode.core.settings, tyfpcode.lang.protocol, tyfpcode.mainform,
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
    function Child(const AName: string): TComponent;
    function Editor: TATSynEdit;
    function TypedLineText: string;
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure Type_(const AText: string);
    procedure OpenUnitWithPrefix(const APrefix: string);
    procedure Answer;
    procedure OpenCompletion(const APrefix: string);
    function QueryEdit: TTyEdit;
    procedure SendKeyTo(AControl: TWinControl; AKey: Word);
    procedure SendChordTo(AControl: TWinControl; AKey: Word;
      AShift: TShiftState);
    procedure ClickAt(AControl: TWinControl; X, Y: Integer);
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
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure CompletionIsAListViewBesideTheCaret;
    procedure TypingNarrowsTheCompletion;
    procedure EnterInsertsTheSelectedItem;
    procedure EscapeClosesAndKeepsTheText;
    procedure TheEditorKeepsFocusWhileTheListIsOpen;
    procedure UpAndDownMoveTheSelection;
    procedure AnAnswerAfterTheTextChangedShowsNothing;
    procedure AnAnswerAfterEscapeShowsNothing;
    procedure LeavingTheLineClosesTheList;
    procedure AnotherCharacterClosesTheList;
    procedure TypingPastTheLastMatchClosesTheList;
    procedure TheCommandCenterDropsFromTheTitleBar;
    procedure DownMovesTheSelectionFromTheQuery;
    procedure EnterRunsTheSelectedCommand;
    procedure CtrlPOpensQuickOpen;
    procedure EscapeReturnsFocusToTheEditor;
    procedure CtrlShiftPInTheQuickPickClosesIt;
    procedure TheTitleBoxClosesAnOpenQuickPick;
    procedure ThePollTickLeavesItOpen;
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
    procedure AClickOnTheIndicatorThatClosesTheListDoesNotReopenIt;
  end;

implementation

const
  OverlaysTreeRemovalDeadlineMs = QWord(30000);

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
  AssertTrue('it is shown', TTyListView(List).Visible);
  AssertTrue('inside the code host',
    TTyListView(List).Parent = Child('CodeHost'));
  AssertNull('no completion host is left',
    FindOwnedComponent(FForm, 'CompletionHost'));
  AssertEquals('360 wide', 360, TTyListView(List).Width);
  AssertEquals('200 tall', 200, TTyListView(List).Height);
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
  AssertEquals('FooB leaves one', 1, Length(FForm.CompletionRowsForTest));
  AssertEquals('FooBar', 'FooBar', FForm.CompletionRowsForTest[0]);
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
    (Child('CompletionList') as TTyListView).Visible);
  AssertEquals('the text is as typed', 'F', TypedLineText);
end;

procedure TMainFormOverlaysTests.TheEditorKeepsFocusWhileTheListIsOpen;
var
  Before: TWinControl;
  List: TTyListView;
begin
  OpenUnitWithPrefix('F');
  Before := FForm.ActiveControl;
  Press(VK_SPACE, [ssCtrl]);
  Answer;
  List := Child('CompletionList') as TTyListView;
  AssertTrue('the list is open', List.Visible);
  AssertFalse('the list does not take the tab stop', List.TabStop);
  AssertFalse('the list does not hold focus', List.Focused);
  AssertTrue('the active control is unchanged', FForm.ActiveControl = Before);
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

procedure TMainFormOverlaysTests.AnAnswerAfterTheTextChangedShowsNothing;
begin
  OpenUnitWithPrefix('F');
  Press(VK_SPACE, [ssCtrl]);
  FForm.Controller.Document.ReplaceText(
    UnicodeString('unit typed;'#10'Fx'#10'end.'#10));
  Answer;
  AssertEquals('a stale answer shows nothing', 0,
    Length(FForm.CompletionRowsForTest));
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
  AssertEquals('no row matches Fz', 0, Length(FForm.CompletionRowsForTest));
  AssertFalse('so the list is closed',
    (Child('CompletionList') as TTyListView).Visible);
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
begin
  for Index := 1 to Length(AText) do
    Windows.SendMessage(AControl.Handle, WM_CHAR, Ord(AText[Index]), 0);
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
  AssertEquals('the first command', 'Open', Titles[0]);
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
  FForm.OpenCommandCenter;
  TypeInto(QueryEdit, 'workbench.find');
  AssertEquals('what was typed is the query', 'workbench.find',
    QueryEdit.Text);
  Titles := FForm.QuickPickTitlesForTest;
  AssertEquals('typing narrows the list', 1, Length(Titles));
  AssertEquals('to Find', 'Find', Titles[0]);
  SendKeyTo(QueryEdit, VK_RETURN);
  FForm.Poll;
  AssertTrue('Enter runs Find', FindBar.Visible);
  AssertFalse('and closes the quick pick', FForm.QuickPickShowing);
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
  Button: TWinControl;
begin
  Button := FForm.CommandCenterButton;
  FForm.OpenCommandCenter;
  TakeActivationAway;
  AssertFalse('losing activation closes the quick pick',
    FForm.QuickPickShowing);
  ClickAt(Button, Button.Width div 4, Button.Height div 2);
  AssertFalse('the press that took activation away does not reopen it',
    FForm.QuickPickShowing);
  ClickAt(Button, Button.Width div 2, Button.Height div 2);
  AssertTrue('the next click on the title box opens it',
    FForm.QuickPickShowing);
  TakeActivationAway;
  FForm.Poll;
  ClickAt(Button, 3 * Button.Width div 4, Button.Height div 2);
  AssertTrue('a click after the poll tick is a click of its own',
    FForm.QuickPickShowing);
end;

procedure TMainFormOverlaysTests.AClickOnARowKeepsTypingInTheQuery;
var
  List: TTyListView;
  Popup: TCustomForm;
  RowY: Integer;
begin
  FForm.OpenCommandCenter;
  Popup := QuickPickWindow;
  List := Child('ResultsList') as TTyListView;
  RowY := 0;
  while (RowY < List.ClientHeight) and (List.GetItemAt(40, RowY) <> 2) do
    Inc(RowY);
  AssertTrue('the third row is on screen', RowY < List.ClientHeight);
  ClickAt(List, 40, RowY);
  AssertEquals('the click selects the row', 2, FForm.QuickPickSelectedForTest);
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
  Panel: Integer;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Panel := StatusPanelOf(AText);
  AssertTrue('a panel holds ' + AText, Panel >= 0);
  for Result := 0 to Bar.ClientWidth - 1 do
    if Bar.PanelAtPos(Result, Bar.Height div 2) = Panel then
      Exit;
  Fail('no point of the status bar is in the panel ' + AText);
end;

procedure TMainFormOverlaysTests.ClickStatusPanel(const AText: string);
var
  Bar: TTyStatusBar;
begin
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Bar.OnMouseUp(Bar, mbLeft, [], PanelX(AText), Bar.Height div 2);
end;

procedure TMainFormOverlaysTests.OpenBuildModes;
var
  Folder: string;
begin
  Folder := FRoot + 'modes' + PathDelim;
  ForceDirectories(Folder);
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
  AssertTrue('a notification alone gives the item text: ' +
    FForm.StatusItemText(siOperations),
    FForm.StatusItemText(siOperations) <> '');
  AssertFalse('but spins nothing', Indicator.Visible or Indicator.Active);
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
  OpenBuildModes;
  Bar := Child('StatusBarControl') as TTyStatusBar;
  Y := Bar.Height div 2;
  ContextText := FForm.StatusItemText(siBuildContext);
  LaunchText := FForm.StatusItemText(siLaunch);
  ClickStatusPanel(ContextText);
  AssertTrue('the list opens', FForm.QuickPickShowing);
  TakeActivationAway;
  AssertFalse('losing activation closes it', FForm.QuickPickShowing);
  Bar.OnMouseDown(Bar, mbLeft, [], PanelX(ContextText), Y);
  Bar.OnMouseUp(Bar, mbLeft, [], PanelX(ContextText), Y);
  AssertFalse('the press that closed it does not reopen it',
    FForm.QuickPickShowing);
  ClickStatusPanel(ContextText);
  AssertTrue('the next click opens it', FForm.QuickPickShowing);
  TakeActivationAway;
  Bar.OnMouseDown(Bar, mbLeft, [], PanelX(LaunchText), Y);
  Bar.OnMouseUp(Bar, mbLeft, [], PanelX(LaunchText), Y);
  AssertTrue('a press on another item opens that item''s list',
    FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplLaunch));
end;

procedure TMainFormOverlaysTests.AClickOnTheIndicatorThatClosesTheListDoesNotReopenIt;
var
  Indicator: TTyActivityIndicator;
begin
  Indicator := Child('StatusIndicator') as TTyActivityIndicator;
  FForm.Operations.StartOperation('build', 'Build', 'demo');
  FForm.Poll;
  AssertTrue('the indicator shows', Indicator.Visible);
  Indicator.OnMouseUp(Indicator, mbLeft, [], 2, 2);
  AssertTrue('a click on it opens the operations list',
    FForm.QuickPickShowing and (FForm.QuickPickListForTest = qplOperations));
  TakeActivationAway;
  AssertFalse('losing activation closes it', FForm.QuickPickShowing);
  Indicator.OnMouseDown(Indicator, mbLeft, [], 2, 2);
  Indicator.OnMouseUp(Indicator, mbLeft, [], 2, 2);
  AssertFalse('the press that closed it does not reopen it',
    FForm.QuickPickShowing);
  Indicator.OnMouseDown(Indicator, mbLeft, [], 2, 2);
  Indicator.OnMouseUp(Indicator, mbLeft, [], 2, 2);
  AssertTrue('the next click opens it', FForm.QuickPickShowing);
end;

initialization
  RegisterTest(TMainFormOverlaysTests);
end.
