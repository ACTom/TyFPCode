unit test_mainform_overlays;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry, ATSynEdit,
  ATSynEdit_Commands, LCLType,
  tyControls.ListView, tyfpcode.app.controller, tyfpcode.core.process,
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
    function Child(const AName: string): TComponent;
    function Editor: TATSynEdit;
    function TypedLineText: string;
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure Type_(const AText: string);
    procedure OpenUnitWithPrefix(const APrefix: string);
    procedure Answer;
    procedure OpenCompletion(const APrefix: string);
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

initialization
  RegisterTest(TMainFormOverlaysTests);
end.
