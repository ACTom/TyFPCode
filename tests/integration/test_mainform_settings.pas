unit test_mainform_settings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Menus, fpcunit, testregistry, ATSynEdit,
  tyfpcode.app.preferences, tyfpcode.ui.optionsframe,
  tyfpcode.ui.optionrow, test_controller, test_design_support;

type
  TMainFormSettingsTests = class(TTyDesignWindowTestCase)
  private
    FDialogs: TFakeAppDialogs;
    function Editor: TATSynEdit;
    function Frame: TTyOptionsFrame;
    function OnDisk(const AName: string): string;
    procedure Open(const AName, AText: string);
    procedure PollFor(AMilliseconds: Integer);
    procedure PollUntilWritten(const APath, APart: string);
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure Put(const AId, AValue: string);
    procedure ShowPage(const APage: string);
    procedure TypeInto(const AId, AText: string);
  protected
    procedure SetUp; override;
  published
    procedure SettingsOpenInADialog;
    procedure EveryPageShowsItsOptions;
    procedure ASearchGoesThroughEveryPage;
    procedure AnOptionIsChangedInItsRow;
    procedure AWrongNumberIsRefusedInItsRow;
    procedure AChangedOptionCanBeReset;
    procedure TheEditorFollowsItsSettings;
    procedure TheThemeAndTheMenuFollow;
    procedure SettingsAreThereAfterARestart;
    procedure SavingTidiesTheText;
    procedure AFileSavesItselfAfterAPause;
    procedure AFileSavesItselfWhenItIsLeft;
    procedure ASaveThatFailsIsToldOnce;
    procedure EveryFileSavesItself;
    procedure AFileIsSavedWhenItsTabIsLeft;
    procedure AFileIsSavedWhenTheProgramIsLeft;
    procedure SavingByItselfLeavesTheLineOfTheCaret;
    procedure ACleanFileIsReloadedWhenItChanges;
    procedure ReloadingTouchesOnlyTheFileThatChanged;
    procedure ChangesOfTheSettingsFileActAtOnce;
    procedure AChangeMetWhileSavingActsToo;
    procedure TheLastSessionStaysClosedWhenAsked;
    procedure ABuildShowsItsOutputWhenAsked;
    procedure TheShellOfANewTerminalIsChosen;
    procedure TheDesignerFollows;
    procedure MakefilesKeepTheirTabs;
    procedure AKeyIsGivenOnTheKeyboardPage;
    procedure ATakenKeyNamesItsOwner;
    procedure ARecordedKeyRunsNothing;
    procedure AKeyThatTypesIsNotOffered;
    procedure TheEditorMenuSwitchesSettings;
    procedure ThePagesLookRight;
  end;

implementation

uses
  Windows, LCLType, Controls, Forms, ATSynEdit_Commands, tyControls.NumericEdit, tyControls.ToggleSwitch,
  tyControls.Edit, tyControls.Base, tyControls.Controller,
  tyfpcode.app.controller, tyfpcode.app.editortabs,
  tyfpcode.app.keybindings,
  tyfpcode.core.options, tyfpcode.core.settings, tyfpcode.mainform,
  tyfpcode.term.session, tyfpcode.term.shells, tyfpcode.ui.keyboardframe, tyfpcode.ui.theme,
  test_support;

procedure TMainFormSettingsTests.SetUp;
begin
  inherited SetUp;
  FDialogs := TFakeAppDialogs.Create;
  Form.SetDialogsForTest(FDialogs);
  FDialogs.UnsavedChoice := tucDiscard;
  while Form.Controller.Documents.Count > 0 do
    Form.Controller.CloseDocument(Form.Controller.Documents.Count - 1);
  Form.RefreshDocumentStrip;
end;

function TMainFormSettingsTests.Editor: TATSynEdit;
begin
  Result := Form.FindComponent('CodeEditor') as TATSynEdit;
end;

function TMainFormSettingsTests.Frame: TTyOptionsFrame;
begin
  Result := Form.SettingsFrame;
end;

function TMainFormSettingsTests.OnDisk(const AName: string): string;
begin
  Result := ReadTestFile(Root + AName);
end;

procedure TMainFormSettingsTests.Open(const AName, AText: string);
begin
  WriteTestFile(Root + AName, AText);
  AssertTrue(AName + ' opens', Form.OpenDocument(Root + AName));
  Form.Poll;
  Form.ActiveControl := Editor;
end;

procedure TMainFormSettingsTests.PollFor(AMilliseconds: Integer);
var
  Until_: QWord;
begin
  Until_ := GetTickCount64 + QWord(AMilliseconds);
  repeat
    Form.Poll;
    Sleep(20);
  until GetTickCount64 >= Until_;
end;

procedure TMainFormSettingsTests.PollUntilWritten(const APath,
  APart: string);
var
  Deadline: QWord;
  Written: string;
begin
  Deadline := GetTickCount64 + 20000;
  repeat
    PollFor(100);
    Written := '';
    if FileExists(APath) then
      Written := ReadTestFile(APath);
  until (Pos(APart, Written) > 0) or (GetTickCount64 > Deadline);
  AssertTrue(APart + ' is written to ' + APath + ': ' + Written,
    Pos(APart, Written) > 0);
end;

procedure TMainFormSettingsTests.Press(AKey: Word; AShift: TShiftState);
var
  Pressed: Word;
begin
  Pressed := AKey;
  Form.OnKeyDown(Form, Pressed, AShift);
end;

procedure TMainFormSettingsTests.Put(const AId, AValue: string);
begin
  Form.Preferences.Put(AId, AValue);
end;

procedure TMainFormSettingsTests.ShowPage(const APage: string);
begin
  Press(VK_LCL_COMMA, [ssCtrl]);
  AssertNotNull('the settings are open', Frame);
  Frame.OpenPage(APage);
end;

procedure TMainFormSettingsTests.TypeInto(const AId, AText: string);
var
  Row: TTyOptionRowFrame;
begin
  Row := Frame.RowOf(AId);
  AssertNotNull(AId + ' has a row', Row);
  TTyCustomEdit(Row.Editor).Text := AText;
  Row.Commit;
end;

procedure TMainFormSettingsTests.SettingsOpenInADialog;
var
  Tabs: Integer;
begin
  Tabs := Form.EditorTabs.Count;
  Press(VK_LCL_COMMA, [ssCtrl]);
  AssertTrue('it is shown', DialogOf(Frame).Visible);
  AssertEquals('Settings', DialogOf(Frame).Caption);
  AssertEquals('on its first page', PageAppearance, Frame.Page);
  AssertEquals('no tab is taken', Tabs, Form.EditorTabs.Count);
end;

procedure TMainFormSettingsTests.EveryPageShowsItsOptions;
var
  Option: TTyOption;
  Page: TTyOptionPage;
  Wanted: string;
begin
  Press(VK_LCL_COMMA, [ssCtrl]);
  AssertEquals('every page is in the list',
    Length(Form.Preferences.Pages), Frame.PagesView.Items.Count);
  for Page in Form.Preferences.Pages do
  begin
    Frame.OpenPage(Page.Id);
    AssertEquals('its title is above', Page.Title,
      Frame.PageTitleLabel.Caption);
    Wanted := '';
    for Option in Form.Preferences.Options do
      if Option.Page = Page.Id then
        Wanted := Wanted + Option.Id + ' ';
    AssertEquals('the options of ' + Page.Id, Trim(Wanted),
      string.Join(' ', Frame.ShownIds));
  end;
  AssertTrue('the last page brings its own frame',
    Form.KeyboardFrame.Visible);
end;

procedure TMainFormSettingsTests.ASearchGoesThroughEveryPage;
begin
  Press(VK_LCL_COMMA, [ssCtrl]);
  Frame.Search('blanks');
  AssertEquals(PrefWhiteSpace + ' ' + PrefTabSpaces + ' ' + PrefTrimSpaces,
    string.Join(' ', Frame.ShownIds));
  AssertEquals('3 options match', Frame.PageTitleLabel.Caption);
  Frame.Search('no such thing');
  AssertEquals('No option matches.', Frame.PageTitleLabel.Caption);
  Frame.Search('');
  AssertEquals('the page is back', PageAppearanceTitle,
    Frame.PageTitleLabel.Caption);
end;

procedure TMainFormSettingsTests.AnOptionIsChangedInItsRow;
var
  Row: TTyOptionRowFrame;
begin
  ShowPage(PageDisplay);
  Row := Frame.RowOf(PrefMinimap);
  AssertFalse('off', TTyToggleSwitch(Row.Editor).Checked);
  TTyToggleSwitch(Row.Editor).Checked := True;
  AssertTrue('the switch acts at once', Editor.OptMinimapVisible);
  TypeInto(PrefFontSize, '14');
  AssertEquals('so does a number', 14, Editor.Font.Size);
  AssertEquals('without a word', '',
    Frame.RowOf(PrefFontSize).ReasonLabel.Caption);
end;

procedure TMainFormSettingsTests.AWrongNumberIsRefusedInItsRow;
var
  Row: TTyOptionRowFrame;
  Wrong: string;
begin
  Form.Show;
  ShowPage(PageDisplay);
  Row := Frame.RowOf(PrefFontSize);
  TypeInto(PrefFontSize, '400');
  AssertEquals('Type a number between 6 and 48.', Row.ReasonLabel.Caption);
  AssertTrue(Row.ReasonLabel.Visible);
  AssertEquals('the last good value holds', 10, Editor.Font.Size);
  AssertEquals('what was typed stays to be corrected', '400',
    TTyCustomEdit(Row.Editor).Text);
  TypeInto(PrefFontSize, '12');
  AssertFalse('the reason goes', Row.ReasonLabel.Visible);
  AssertEquals(12, Editor.Font.Size);
  for Wrong in TStringArray.Create('400', '') do
  begin
    DialogOf(Frame).ActiveControl := Row.Editor;
    TTyCustomEdit(Row.Editor).Text := Wrong;
    DialogOf(Frame).ActiveControl := Frame.SearchBox;
    AssertEquals('leaving the field changes nothing', 12, Editor.Font.Size);
    AssertTrue('and says why: ' + Wrong, Row.ReasonLabel.Visible);
  end;
end;

procedure TMainFormSettingsTests.AChangedOptionCanBeReset;
var
  Row: TTyOptionRowFrame;
begin
  ShowPage(PageDisplay);
  Row := Frame.RowOf(PrefFontSize);
  AssertFalse('nothing to reset', Row.ResetButton.Visible);
  TypeInto(PrefFontSize, '14');
  AssertTrue('now there is', Row.ResetButton.Visible);
  Row.ResetButton.OnClick(Row.ResetButton);
  AssertEquals(10, Editor.Font.Size);
  AssertEquals('10', TTyCustomEdit(Row.Editor).Text);
  AssertFalse(Row.ResetButton.Visible);
end;

procedure TMainFormSettingsTests.TheEditorFollowsItsSettings;
var
  Second: TATSynEdit;
begin
  Second := Form.FindComponent('SecondEditor') as TATSynEdit;
  AssertEquals('Consolas', Editor.Font.Name);
  AssertEquals('blanks for tabs', True, Editor.OptTabSpaces);
  Put(PrefFont, 'Courier New');
  AssertEquals('Courier New', Editor.Font.Name);
  AssertEquals('the other views too', 'Courier New', Second.Font.Name);
  Put(PrefLineSpacing, '4');
  AssertEquals(4, Editor.OptSpacingBottom);
  Put(PrefLineNumbers, LineNumbersAll);
  AssertTrue(Editor.OptNumbersStyle = TATEditorNumbersStyle.All);
  Put(PrefLineNumbers, LineNumbersNone);
  AssertTrue(Editor.OptNumbersStyle = TATEditorNumbersStyle.None);
  Put(PrefCurrentLine, OptionOn);
  AssertTrue(Editor.OptShowCurLine);
  Put(PrefWhiteSpace, WhiteSpaceTrailing);
  AssertTrue(Editor.OptUnprintedVisible and
    Editor.OptUnprintedSpacesTrailing);
  Put(PrefWhiteSpace, WhiteSpaceNone);
  AssertFalse(Editor.OptUnprintedVisible);
  Put(PrefIndentGuides, OptionOff);
  AssertFalse(Editor.OptShowIndentLines);
  Put(PrefMargin, '100');
  AssertEquals(100, Editor.OptMarginRight);
  Put(PrefWrap, WrapAtWindow);
  AssertTrue(Editor.OptWrapMode = TATEditorWrapMode.ModeOn);
  Put(PrefLigatures, OptionOn);
  AssertTrue(Editor.OptShowFontLigatures);
  Put(PrefCaretBlink, OptionOff);
  AssertFalse(Editor.OptCaretBlinkEnabled);
  Put(PrefScrollPastEnd, OptionOn);
  AssertTrue(Editor.OptLastLineOnTop);
  Put(PrefTabSize, '4');
  AssertEquals(4, Editor.OptTabSize);
  Put(PrefTabSpaces, OptionOff);
  AssertFalse(Editor.OptTabSpaces);
  Put(PrefAutoIndent, OptionOff);
  AssertFalse(Editor.OptAutoIndent);
  Put(PrefPairs, OptionOff);
  AssertEquals('', UTF8Encode(Editor.OptAutoPairChars));
  Put(PrefCopyLine, OptionOff);
  AssertFalse(Editor.OptCopyLinesIfNoSel or Editor.OptCutLinesIfNoSel);
  Put(PrefWheelZoom, OptionOff);
  AssertFalse(Editor.OptMouseWheelZooms);
end;

procedure TMainFormSettingsTests.TheThemeAndTheMenuFollow;
var
  Menu: TMainMenu;
begin
  Put(PrefTheme, ThemeLight);
  AssertTrue('light', ActiveProductTheme = ptLight);
  Put(PrefTheme, ThemeDark);
  AssertTrue('dark', ActiveProductTheme = ptDark);
  Menu := Form.FindComponent('MainMenu') as TMainMenu;
  AssertNotNull('pictures', Menu.Images);
  Put(PrefMenuIcons, OptionOff);
  AssertNull('no pictures', Menu.Images);
  Put(PrefAnimations, AnimateNever);
  AssertTrue(TyDefaultController.AnimationMode = tamNever);
  Put(PrefAnimations, AnimateAsSystem);
  AssertTrue(TyDefaultController.AnimationMode = tamFollowSystem);
end;

procedure TMainFormSettingsTests.SettingsAreThereAfterARestart;
var
  Next: TMainForm;
begin
  Put(PrefFontSize, '14');
  Put(PrefWrap, WrapAtMargin);
  Put(PrefMenuIcons, OptionOff);
  PollUntilWritten(TyFPCodeUserDataDirectory + UserSettingsFileName,
    PrefFontSize + '=14');
  Next := TMainForm.Create(nil);
  try
    AssertEquals(14, (Next.FindComponent('CodeEditor') as
      TATSynEdit).Font.Size);
    AssertTrue((Next.FindComponent('CodeEditor') as TATSynEdit).OptWrapMode
      = TATEditorWrapMode.AtWindowOrMargin);
    AssertNull((Next.FindComponent('MainMenu') as TMainMenu).Images);
  finally
    Next.Free;
  end;
end;

procedure TMainFormSettingsTests.SavingTidiesTheText;
begin
  Put(PrefTrimSpaces, OptionOn);
  Put(PrefFinalLineEnd, OptionOn);
  Open('a.txt', 'one  '#10'two');
  Editor.DoCaretSingle(1, 1);
  Editor.TextInsertAtCarets('x', False, False, False);
  Press(VK_S, [ssCtrl]);
  AssertEquals('one'#10'txwo'#10, OnDisk('a.txt'));
  AssertEquals('the caret stays', 2, Editor.Carets[0].PosX);
  AssertFalse(Form.Controller.Document.Modified);
  Press(VK_Z, [ssCtrl]);
  AssertEquals('the tidying is one step', 'one  '#10'txwo',
    StringReplace(UTF8Encode(Form.Controller.Document.Text), #13, '',
    [rfReplaceAll]));
end;

procedure TMainFormSettingsTests.AFileSavesItselfAfterAPause;
var
  Deadline: QWord;
begin
  Open('a.txt', 'one'#10);
  Editor.TextInsertAtCarets('x', False, False, False);
  PollFor(300);
  AssertEquals('not unless it is wanted', 'one'#10, OnDisk('a.txt'));
  Put(PrefAutoSaveDelay, '300');
  Put(PrefAutoSave, AutoSaveDelayed);
  Form.Poll;
  AssertEquals('not at once', 'one'#10, OnDisk('a.txt'));
  Deadline := GetTickCount64 + 20000;
  while (OnDisk('a.txt') = 'one'#10) and (GetTickCount64 < Deadline) do
    PollFor(100);
  AssertEquals('xone'#10, OnDisk('a.txt'));
end;

procedure TMainFormSettingsTests.AFileSavesItselfWhenItIsLeft;
begin
  Form.Show;
  Open('a.txt', 'one'#10);
  Put(PrefAutoSave, AutoSaveOnLeave);
  Editor.TextInsertAtCarets('x', False, False, False);
  Form.Poll;
  AssertEquals('not while it is edited', 'one'#10, OnDisk('a.txt'));
  Press(VK_F, [ssCtrl]);
  Form.Poll;
  AssertEquals('xone'#10, OnDisk('a.txt'));
end;

procedure TMainFormSettingsTests.ASaveThatFailsIsToldOnce;
var
  Deadline: QWord;
begin
  Open('a.txt', 'one'#10);
  Put(PrefAutoSaveDelay, '300');
  Put(PrefAutoSave, AutoSaveDelayed);
  AssertEquals(0, FileSetAttr(Root + 'a.txt', faReadOnly));
  try
    Editor.TextInsertAtCarets('x', False, False, False);
    Deadline := GetTickCount64 + 20000;
    while (Length(Form.NotificationTitlesForTest) = 0) and
      (GetTickCount64 < Deadline) do
      PollFor(100);
    PollFor(700);
    AssertEquals('nobody is interrupted', 0, FDialogs.Messages.Count);
    AssertEquals('it is told once', 1, Length(Form.NotificationTitlesForTest));
    AssertTrue('with the file: ' + Form.NotificationDetailsForTest[0],
      Pos('a.txt', Form.NotificationDetailsForTest[0]) > 0);
  finally
    FileSetAttr(Root + 'a.txt', 0);
  end;
  Editor.TextInsertAtCarets('y', False, False, False);
  PollUntilWritten(Root + 'a.txt', 'y');
  AssertEquals('the next change is tried again',
    UTF8Encode(Form.Controller.Document.Text), OnDisk('a.txt'));
  AssertTrue(OnDisk('a.txt'), Pos('y', OnDisk('a.txt')) > 0);
end;

procedure TMainFormSettingsTests.EveryFileSavesItself;
begin
  Open('a.txt', 'one'#10);
  Put(PrefAutoSaveDelay, '300');
  Put(PrefAutoSave, AutoSaveDelayed);
  Editor.TextInsertAtCarets('x', False, False, False);
  Open('b.txt', 'two'#10);
  PollFor(700);
  AssertEquals('the one that is not shown too', 'xone'#10,
    OnDisk('a.txt'));
end;

procedure TMainFormSettingsTests.AFileIsSavedWhenItsTabIsLeft;
begin
  Form.Show;
  Open('b.txt', 'two'#10);
  Open('a.txt', 'one'#10);
  Put(PrefAutoSave, AutoSaveOnLeave);
  Editor.TextInsertAtCarets('x', False, False, False);
  Form.Poll;
  AssertEquals('not while it is edited', 'one'#10, OnDisk('a.txt'));
  Form.ActivateTab(Form.EditorTabs.IndexOfPath(Root + 'b.txt'));
  Form.Poll;
  AssertEquals('xone'#10, OnDisk('a.txt'));
end;

procedure TMainFormSettingsTests.AFileIsSavedWhenTheProgramIsLeft;
begin
  Form.Show;
  Open('a.txt', 'one'#10);
  Put(PrefAutoSave, AutoSaveOnLeave);
  Editor.TextInsertAtCarets('x', False, False, False);
  Form.Poll;
  Application.IntfAppActivate;
  Application.IntfAppDeactivate;
  Form.Poll;
  AssertEquals('xone'#10, OnDisk('a.txt'));
end;

procedure TMainFormSettingsTests.SavingByItselfLeavesTheLineOfTheCaret;
begin
  Open('a.txt', 'one  '#10'  '#10'three  '#10);
  Put(PrefTrimSpaces, OptionOn);
  Put(PrefAutoSaveDelay, '300');
  Put(PrefAutoSave, AutoSaveDelayed);
  Editor.DoCaretSingle(2, 1);
  Editor.DoCommand(cCommand_TextInsert, TATCommandInvoke.Internal, 'if x ');
  PollFor(700);
  AssertEquals('what is being typed stays', 'one'#10'  if x '#10'three'#10,
    OnDisk('a.txt'));
  AssertEquals('and so does the caret', 7, Editor.Carets[0].PosX);
  Editor.DoCommand(cCommand_TextInsert, TATCommandInvoke.Internal, 'then ');
  Press(VK_S, [ssCtrl]);
  AssertEquals('Ctrl+S tidies every line', 'one'#10'  if x then'#10 +
    'three'#10, OnDisk('a.txt'));
end;

procedure TMainFormSettingsTests.ReloadingTouchesOnlyTheFileThatChanged;
var
  Round_: Integer;
begin
  Open('b.txt', 'two'#10);
  Editor.TextInsertAtCarets('mine ', False, False, False);
  Open('a.txt', 'one'#10);
  Put(PrefAutoReload, OptionOn);
  Sleep(20);
  WriteTestFile(Root + 'a.txt', 'other one'#10);
  WriteTestFile(Root + 'b.txt', 'other two'#10);
  for Round_ := 1 to 60 do
  begin
    Form.ActivateTab(Form.EditorTabs.IndexOfPath(Root + 'a.txt'));
    Form.Poll;
    Form.ActivateTab(Form.EditorTabs.IndexOfPath(Root + 'b.txt'));
    Form.Poll;
    Sleep(10);
    AssertEquals('the words of the user stay', 'mine two'#10,
      UTF8Encode(Form.Controller.Document.Text));
  end;
end;

procedure TMainFormSettingsTests.ChangesOfTheSettingsFileActAtOnce;
var
  Path: string;

  procedure WaitFor(const AText: string);
  var
    Deadline: QWord;
  begin
    Deadline := GetTickCount64 + 20000;
    while (not FileExists(Path) or (Pos(AText, ReadTestFile(Path)) = 0)) and
      (GetTickCount64 < Deadline) do
      PollFor(50);
  end;

begin
  Path := Form.Settings.Path;
  Put(PrefFontSize, '14');
  WaitFor(PrefFontSize + '=14');
  WriteTestFile(Path, StringReplace(ReadTestFile(Path), PrefFontSize + '=14',
    PrefFontSize + '=17', []) + 'keys.workbench.run=Ctrl+Alt+F9'#10);
  PollFor(1500);
  AssertEquals('an option', 17, Editor.Font.Size);
  AssertEquals('a key', 'Ctrl+Alt+F9',
    Form.Keybindings.ChordOf('workbench.run'));
  Put(PrefTabSize, '7');
  WaitFor(PrefTabSize + '=7');
  AssertTrue('and it is not written over', Pos(PrefFontSize + '=17',
    ReadTestFile(Path)) > 0);
end;

procedure TMainFormSettingsTests.ACleanFileIsReloadedWhenItChanges;
begin
  Open('a.txt', 'one'#10);
  Put(PrefAutoReload, OptionOn);
  Sleep(20);
  WriteTestFile(Root + 'a.txt', 'other text'#10);
  PollFor(400);
  AssertEquals('other text', UTF8Encode(Editor.Strings.Lines[0]));
  Editor.TextInsertAtCarets('x', False, False, False);
  WriteTestFile(Root + 'a.txt', 'a third text'#10);
  PollFor(400);
  AssertEquals('changes of the user are never thrown away', 'xother text',
    UTF8Encode(Editor.Strings.Lines[0]));
end;

procedure TMainFormSettingsTests.AChangeMetWhileSavingActsToo;
var
  Deadline: QWord;
  Path: string;
begin
  Path := Form.Settings.Path;
  Put(PrefFontSize, '14');
  PollUntilWritten(Path, PrefFontSize + '=14');
  WriteTestFile(Path, StringReplace(ReadTestFile(Path), PrefFontSize + '=14',
    PrefFontSize + '=17', []));
  Form.Settings.Values['own'] := '1';
  Form.Settings.Save;
  Deadline := GetTickCount64 + 8000;
  while (Editor.Font.Size <> 17) and (GetTickCount64 < Deadline) do
    PollFor(100);
  AssertEquals('the editor takes it', 17, Editor.Font.Size);
end;

procedure TMainFormSettingsTests.TheLastSessionStaysClosedWhenAsked;
var
  Next: TMainForm;
begin
  Open('a.txt', 'one'#10);
  Open('b.txt', 'two'#10);
  Form.CloseTab(Form.EditorTabs.IndexOfKind(etkWelcome));
  Put(PrefRestoreSession, OptionOff);
  PollUntilWritten(TyFPCodeUserDataDirectory + UserSettingsFileName,
    PrefRestoreSession + '=' + OptionOff);
  Form.Close;
  Next := TMainForm.Create(nil);
  try
    AssertTrue(Next.OpenDocument(Root + 'b.txt'));
    AssertEquals('only what was opened', 1,
      Next.Controller.Documents.Count);
  finally
    Next.Free;
  end;
end;

procedure TMainFormSettingsTests.ABuildShowsItsOutputWhenAsked;
begin
  Form.SelectBottomPageForTest('problems');
  Put(PrefShowOutput, OptionOn);
  Form.NoteBuildStartedForTest;
  AssertEquals('output', Form.ShelfPageForTest);
end;

procedure TMainFormSettingsTests.TheShellOfANewTerminalIsChosen;
var
  Profile: TTyShellProfile;
begin
  AssertEquals('the first one found', DetectShells[0].Name,
    Form.ShellProfileForTest.Name);
  for Profile in DetectShells do
  begin
    Put(PrefShell, Profile.Name);
    AssertEquals(Profile.Name, Form.ShellProfileForTest.Name);
  end;
end;

procedure TMainFormSettingsTests.TheDesignerFollows;
begin
  Put(PrefDesignGrid, OptionOff);
  Put(PrefDesignGridSize, '16');
  AssertFalse(Form.DesignCanvas.Options.ShowGrid);
  AssertEquals(16, Form.DesignCanvas.Options.GridSize);
  AssertTrue('the rest stays', Form.DesignCanvas.Options.SnapToGuides);
end;

procedure TMainFormSettingsTests.MakefilesKeepTheirTabs;
begin
  Open('Makefile', 'all:'#10#9'fpc'#10);
  AssertFalse('a tab in a Makefile', Editor.OptTabSpaces);
  Open('a.pas', 'unit a;'#10);
  AssertTrue('blanks elsewhere', Editor.OptTabSpaces);
end;

procedure TMainFormSettingsTests.AKeyIsGivenOnTheKeyboardPage;
var
  Keys: TTyKeyboardFrame;
begin
  Form.OpenKeybindings;
  Keys := Form.KeyboardFrame;
  AssertTrue('the page is shown', Keys.Visible);
  Keys.Filter('build all');
  AssertEquals('found by its words', 'workbench.buildall',
    string.Join(' ', Keys.Ids));
  AssertTrue(Keys.Select('workbench.buildall'));
  AssertEquals('Run: Build All Projects', Keys.CommandLabel.Caption);
  AssertFalse('nothing to assign yet', Keys.AssignButton.Enabled);
  Keys.KeyEdit.HotKey := ShortCut(VK_F9, [ssCtrl, ssAlt]);
  AssertTrue(Keys.AssignButton.Enabled);
  AssertEquals('nobody has it', '', Keys.ConflictLabel.Caption);
  Keys.AssignButton.OnClick(Keys.AssignButton);
  AssertEquals('Ctrl+Alt+F9',
    Form.Keybindings.ChordOf('workbench.buildall'));
  Keys.ResetKeyButton.OnClick(Keys.ResetKeyButton);
  AssertEquals('', Form.Keybindings.ChordOf('workbench.buildall'));
end;

procedure TMainFormSettingsTests.ATakenKeyNamesItsOwner;
var
  Keys: TTyKeyboardFrame;
begin
  Form.OpenKeybindings;
  Keys := Form.KeyboardFrame;
  Keys.Select('workbench.buildall');
  Keys.KeyEdit.HotKey := ShortCut(VK_F9, [ssCtrl]);
  AssertTrue('the owner is named: ' + Keys.ConflictLabel.Caption,
    Pos('Ctrl+F9 is taken by Run: Build.', Keys.ConflictLabel.Caption) = 1);
  Keys.AssignButton.OnClick(Keys.AssignButton);
  AssertEquals('the user''s comes first', 'workbench.buildall',
    Form.Keybindings.CommandsFor('Ctrl+F9', [])[0]);
  Keys.Select('workbench.build');
  Keys.RemoveKeyButton.OnClick(Keys.RemoveKeyButton);
  AssertEquals('', Form.Keybindings.ChordOf('workbench.build'));
  Keys.ResetAllButton.OnClick(Keys.ResetAllButton);
  AssertEquals('Ctrl+F9', Form.Keybindings.ChordOf('workbench.build'));
  AssertEquals('', Form.Keybindings.ChordOf('workbench.buildall'));
end;

procedure TMainFormSettingsTests.ARecordedKeyRunsNothing;
var
  Keys: TTyKeyboardFrame;
begin
  Form.Show;
  Open('a.pas', 'unit a;'#10);
  Form.OpenKeybindings;
  Keys := Form.KeyboardFrame;
  Keys.Select('workbench.buildall');
  DialogOf(Frame).ActiveControl := Keys.KeyEdit;
  SendMessage(Keys.KeyEdit.Handle, WM_KEYDOWN, VK_F5, 0);
  AssertEquals('the key is recorded', ShortCut(VK_F5, []),
    Keys.KeyEdit.HotKey);
  AssertEquals('and its command does not run', 0,
    Length(Form.Controller.BreakpointLines(Root + 'a.pas')));
  AssertTrue('its owner is named: ' + Keys.ConflictLabel.Caption,
    Pos('F5 is taken by', Keys.ConflictLabel.Caption) = 1);
end;

procedure TMainFormSettingsTests.AKeyThatTypesIsNotOffered;
var
  Keys: TTyKeyboardFrame;
begin
  Form.OpenKeybindings;
  Keys := Form.KeyboardFrame;
  Keys.Select('workbench.buildall');
  Keys.KeyEdit.HotKey := ShortCut(VK_A, []);
  AssertFalse('a letter is needed for typing', Keys.AssignButton.Enabled);
  AssertTrue('which is said: ' + Keys.ConflictLabel.Caption,
    Pos('A is needed for typing', Keys.ConflictLabel.Caption) = 1);
end;

procedure TMainFormSettingsTests.TheEditorMenuSwitchesSettings;
begin
  Form.Commands.Run('editor.wrap');
  AssertEquals(WrapAtWindow, Form.Preferences.Value(PrefWrap));
  Form.Commands.Run('editor.wrap');
  AssertEquals(WrapOff, Form.Preferences.Value(PrefWrap));
  Form.Commands.Run('editor.minimap');
  AssertTrue(Editor.OptMinimapVisible);
  Form.Commands.Run('editor.whitespace');
  AssertTrue(Editor.OptUnprintedVisible);
  Form.Commands.Run('editor.linenumbers');
  AssertEquals(LineNumbersAll, Form.Preferences.Value(PrefLineNumbers));
end;

procedure TMainFormSettingsTests.ThePagesLookRight;
var
  Index: Integer;
begin
  Form.Show;
  ShowPage(PageDisplay);
  for Index := 0 to High(Form.Preferences.Pages) do
  begin
    Frame.OpenPage(Form.Preferences.Pages[Index].Id);
    Form.Poll;
    AssertTidy(Frame, Form.Preferences.Pages[Index].Id);
    KeepPictureOf(DialogOf(Frame), 'settings-' + Form.Preferences.Pages[Index].Id);
  end;
  Frame.Search('line');
  AssertTidy(Frame, 'what was found');
  KeepPictureOf(DialogOf(Frame), 'settings-search');
end;

initialization
  RegisterTest(TMainFormSettingsTests);

end.
