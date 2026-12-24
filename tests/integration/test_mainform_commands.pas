unit test_mainform_commands;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Menus, fpcunit, testregistry, ATSynEdit,
  tyfpcode.app.commandcenter, tyfpcode.ui.findbar, test_controller,
  test_design_support;

type
  TMainFormCommandsTests = class(TTyDesignWindowTestCase)
  private
    FDialogs: TFakeAppDialogs;
    FTaken: Boolean;
    function Command(const AId: string): TTyCenterItem;
    function Editor: TATSynEdit;
    function EditorText: string;
    function FindBar: TTyFindBarFrame;
    function Item(const APath: string): TMenuItem;
    function ItemsOf(const APath: string): string;
    function MakeFile(const AName, AText: string): string;
    procedure Open(const AName, AText: string);
    procedure OpenTool;
    procedure PickLine(const AText: string);
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure Put(ALine, AColumn: Integer);
    function ProjectText: string;
    function ToolFile(const AName: string): string;
  protected
    procedure SetUp; override;
  published
    procedure EveryCommandRunsSomething;
    procedure AMenuShowsKeysAndWhatCannotBeDoneNow;
    procedure AMenuEntryDoesItsWork;
    procedure KeysOfTheMenuAreNotRunTwice;
    procedure AKeyOfTheUserReplacesTheOldOne;
    procedure AKeyThatCannotActStaysWithTheControl;
    procedure UndoAndRedoFollowTheEditor;
    procedure UndoComesBackWithTheTab;
    procedure TheClipboardEntriesWorkInTheEditor;
    procedure ATextFieldWithTheFocusIsEdited;
    procedure LinesAreCommentedAndMoved;
    procedure TheCaseOfASelectionIsChanged;
    procedure RecentFilesAreOffered;
    procedure FindCountsAndGoesBothWays;
    procedure ReplacingAllIsOneStep;
    procedure ReplaceGoesOnToTheNextMatch;
    procedure TheFindBarClosesWithEscape;
    procedure GoToLineAsksForALine;
    procedure BackReturnsFromAJump;
    procedure BackLeavesTheDesign;
    procedure ProblemsAreVisitedInTurn;
    procedure SaveAsGivesTheTabItsNewName;
    procedure SaveAsTakesTheFormAlong;
    procedure ShiftTabUnindentsTheSelection;
    procedure TheFindBarGoesWithTheCode;
    procedure CommandsFollowTheViewWithTheFocus;
    procedure AltGrTypes;
    procedure AFileOfMixedLineEndsSaysWhyItIsNotSaved;
    procedure WrappingAtTheMarginIsSwitchedOff;
    procedure EveryCaretCommentsItsLine;
    procedure TheFindBarIsNotHiddenByItsOwnButton;
    procedure SaveAllSavesEveryFile;
    procedure CloseAllAsksForWhatIsUnsaved;
    procedure AFileJoinsAndLeavesTheProject;
    procedure ClosingAProjectClosesItsFiles;
    procedure ModesAndPlatformsAreInTheProjectMenu;
    procedure TheToolWindowsAreMarkedWhenShown;
    procedure ExitClosesTheWindow;
  end;

implementation

uses
  Windows, Forms, LCLType, LMessages, Clipbrd, Controls, tyControls.Edit,
  tyfpcode.app.commands, tyfpcode.app.keybindings, tyfpcode.app.quickpick,
  tyfpcode.app.controller, tyfpcode.app.editortabs,
  tyfpcode.app.preferences, tyfpcode.create.builtin, tyfpcode.mainform,
  test_project_support, test_support;

const
  ThreeLines = 'unit a;'#10'begin'#10'end.'#10;

procedure TMainFormCommandsTests.SetUp;
begin
  inherited SetUp;
  FDialogs := TFakeAppDialogs.Create;
  Form.SetDialogsForTest(FDialogs);
  FDialogs.UnsavedChoice := tucDiscard;
  while Form.Controller.Documents.Count > 0 do
    Form.Controller.CloseDocument(Form.Controller.Documents.Count - 1);
  Form.RefreshDocumentStrip;
end;

function TMainFormCommandsTests.Command(const AId: string): TTyCenterItem;
begin
  Form.Commands.Refresh(AId);
  AssertTrue(AId + ' is a command', Form.Commands.TryFind(AId, Result));
end;

function TMainFormCommandsTests.Editor: TATSynEdit;
begin
  Result := Form.FindComponent('CodeEditor') as TATSynEdit;
end;

function TMainFormCommandsTests.EditorText: string;
begin
  Result := StringReplace(UTF8Encode(Form.Controller.Document.Text), #13, '',
    [rfReplaceAll]);
end;

function TMainFormCommandsTests.FindBar: TTyFindBarFrame;
begin
  Result := Form.FindBar;
end;

function TMainFormCommandsTests.Item(const APath: string): TMenuItem;
var
  Part: string;
  Parent: TMenuItem;
begin
  Result := (Form.FindComponent('MainMenu') as TMainMenu).Items;
  for Part in APath.Split(['>']) do
  begin
    Parent := Result;
    if Assigned(Parent.OnClick) then
      Parent.OnClick(Parent);
    Result := Parent.Find(Trim(Part));
    AssertNotNull(APath + ' has ' + Part, Result);
  end;
end;

function TMainFormCommandsTests.ItemsOf(const APath: string): string;
var
  Index: Integer;
  Parent: TMenuItem;
begin
  Parent := Item(APath);
  Parent.OnClick(Parent);
  Result := '';
  for Index := 0 to Parent.Count - 1 do
  begin
    if Parent[Index].Checked then
      Result := Result + '*';
    Result := Result + Parent[Index].Caption + '|';
  end;
end;

function TMainFormCommandsTests.MakeFile(const AName, AText: string): string;
begin
  Result := Root + AName;
  WriteTestFile(Result, AText);
end;

procedure TMainFormCommandsTests.Open(const AName, AText: string);
begin
  AssertTrue(AName + ' opens', Form.OpenDocument(MakeFile(AName, AText)));
  Form.Poll;
  Form.ActiveControl := Editor;
end;

function TMainFormCommandsTests.ToolFile(const AName: string): string;
begin
  Result := Root + 'Tool' + PathDelim + AName;
end;

procedure TMainFormCommandsTests.OpenTool;
begin
  CreateTemplateProject(BuiltinConsoleId, 'Tool', Root + 'Tool');
  AssertTrue('the project opens', Form.OpenDocument(ToolFile('Tool.lpi')));
  Form.Poll;
end;

function TMainFormCommandsTests.ProjectText: string;
begin
  Result := ReadTestFile(ToolFile('Tool.lpi')) +
    ReadTestFile(Form.Controller.Project.MainUnitPath);
end;

procedure TMainFormCommandsTests.Press(AKey: Word; AShift: TShiftState);
var
  Pressed: Word;
begin
  Pressed := AKey;
  Form.OnKeyDown(Form, Pressed, AShift);
  FTaken := Pressed = 0;
end;

procedure TMainFormCommandsTests.Put(ALine, AColumn: Integer);
begin
  Editor.DoCaretSingle(AColumn - 1, ALine - 1);
end;

procedure TMainFormCommandsTests.EveryCommandRunsSomething;
var
  Spec: TTyCommandSpec;
begin
  for Spec in WorkbenchCommands do
    AssertTrue(Spec.Id + ' runs something', Form.Commands.IsBound(Spec.Id));
end;

procedure TMainFormCommandsTests.AMenuShowsKeysAndWhatCannotBeDoneNow;
var
  Save: TMenuItem;
begin
  Save := Item('&File > Save');
  AssertFalse('there is nothing to save', Save.Enabled);
  AssertTrue('and it says so', Save.Hint <> '');
  AssertEquals('its key is shown', ShortCut(VK_S, [ssCtrl]), Save.ShortCut);
  AssertFalse('nor to undo', Item('&Edit > Undo').Enabled);
  Open('a.pas', ThreeLines);
  AssertFalse('nothing has changed yet', Item('&File > Save').Enabled);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  AssertTrue('now there is', Item('&File > Save').Enabled);
  AssertEquals('without a reason', '', Item('&File > Save').Hint);
  AssertTrue('an entry has its picture', Save.ImageIndex >= 0);
end;

procedure TMainFormCommandsTests.AMenuEntryDoesItsWork;
begin
  Open('a.pas', ThreeLines);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  AssertTrue('changed', Form.Controller.Document.Modified);
  Item('&File > Save').Click;
  AssertFalse('and saved', Form.Controller.Document.Modified);
  AssertEquals('{x}' + ThreeLines, ReadTestFile(Root + 'a.pas'));
end;

procedure TMainFormCommandsTests.KeysOfTheMenuAreNotRunTwice;
var
  Message: TLMKey;
begin
  Open('a.pas', ThreeLines);
  Item('&Edit > Undo');
  Message := Default(TLMKey);
  Message.CharCode := VK_S;
  AssertFalse('the form leaves shortcuts to the list of commands',
    Form.IsShortcut(Message));
end;

procedure TMainFormCommandsTests.AKeyOfTheUserReplacesTheOldOne;
begin
  Open('a.pas', ThreeLines);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  Form.Keybindings.RegisterBinding('workbench.save', 'Ctrl+Alt+S', '', '',
    KeyPriorityUser, KeySourceUser);
  Press(VK_S, [ssCtrl]);
  AssertTrue('the old key does nothing', Form.Controller.Document.Modified);
  Press(VK_S, [ssCtrl, ssAlt]);
  AssertFalse('the new one saves', Form.Controller.Document.Modified);
  AssertEquals('and stands in the menu', ShortCut(VK_S, [ssCtrl, ssAlt]),
    Item('&File > Save').ShortCut);
end;

procedure TMainFormCommandsTests.AKeyThatCannotActStaysWithTheControl;
begin
  Open('a.pas', ThreeLines);
  Press(VK_Z, [ssCtrl]);
  AssertFalse('there is nothing to undo', FTaken);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  Press(VK_Z, [ssCtrl]);
  AssertTrue('now there is', FTaken);
end;

procedure TMainFormCommandsTests.UndoAndRedoFollowTheEditor;
begin
  Open('a.pas', ThreeLines);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  AssertEquals('{x}' + ThreeLines, EditorText);
  AssertTrue('it can be undone', Item('&Edit > Undo').Enabled);
  AssertFalse('nothing can be redone', Item('&Edit > Redo').Enabled);
  Item('&Edit > Undo').Click;
  AssertEquals('undone', ThreeLines, EditorText);
  AssertTrue('now it can', Item('&Edit > Redo').Enabled);
  Press(VK_Z, [ssCtrl, ssShift]);
  AssertEquals('redone', '{x}' + ThreeLines, EditorText);
end;

procedure TMainFormCommandsTests.UndoComesBackWithTheTab;
begin
  Open('a.pas', ThreeLines);
  Put(2, 3);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  Open('b.pas', ThreeLines);
  AssertFalse('the other file has its own', Item('&Edit > Undo').Enabled);
  Form.ActivateTab(0);
  Form.Poll;
  AssertEquals('the caret is where it was', 1, Editor.Carets[0].PosY);
  AssertTrue('and so is the change', Item('&Edit > Undo').Enabled);
  Item('&Edit > Undo').Click;
  AssertEquals(ThreeLines, EditorText);
end;

procedure TMainFormCommandsTests.TheClipboardEntriesWorkInTheEditor;
begin
  Open('a.pas', ThreeLines);
  Editor.DoCaretSingle(0, 0, 4, 0);
  Item('&Edit > Copy').Click;
  AssertEquals('copied', 'unit', Clipboard.AsText);
  Item('&Edit > Cut').Click;
  AssertEquals('cut', ' a;'#10'begin'#10'end.'#10, EditorText);
  Item('&Edit > Paste').Click;
  AssertEquals('pasted', ThreeLines, EditorText);
  Item('&Edit > Select All').Click;
  AssertEquals('all of it', Length(ThreeLines),
    Length(StringReplace(UTF8Encode(Editor.TextSelected), #13, '',
    [rfReplaceAll])));
end;

procedure TMainFormCommandsTests.ATextFieldWithTheFocusIsEdited;
begin
  Form.Show;
  Open('a.pas', ThreeLines);
  Item('&Search > Find...').Click;
  AssertTrue('the find box has the focus',
    Form.ActiveControl = FindBar.FindEdit);
  FindBar.FindEdit.Text := 'needle';
  AssertFalse('a field has no lines to move',
    Item('&Edit > Lines > Move Line Up').Enabled);
  Item('&Edit > Select All').Click;
  AssertEquals('the text of the field', 6, FindBar.FindEdit.SelLength);
  Item('&Edit > Cut').Click;
  AssertEquals('is cut', '', FindBar.FindEdit.Text);
  AssertEquals('and not the editor''s', ThreeLines, EditorText);
end;

procedure TMainFormCommandsTests.LinesAreCommentedAndMoved;
begin
  Open('a.pas', ThreeLines);
  Editor.DoCaretSingle(0, 2, 0, 0);
  Press(VK_LCL_SLASH, [ssCtrl]);
  AssertEquals('two lines', '// unit a;'#10'// begin'#10'end.'#10,
    EditorText);
  Item('&Edit > Undo').Click;
  AssertEquals('one step', ThreeLines, EditorText);
  Put(2, 1);
  Item('&Edit > Lines > Move Line Up').Click;
  AssertEquals('begin'#10'unit a;'#10'end.'#10, EditorText);
  Item('&Edit > Lines > Move Line Down').Click;
  AssertEquals(ThreeLines, EditorText);
  Item('&Edit > Lines > Duplicate Line').Click;
  AssertEquals('unit a;'#10'begin'#10'begin'#10'end.'#10, EditorText);
  Item('&Edit > Lines > Delete Line').Click;
  AssertEquals(ThreeLines, EditorText);
  Open('a.md', 'text'#10);
  AssertFalse('Markdown has no line comments',
    Item('&Edit > Toggle Comment').Enabled);
end;

procedure TMainFormCommandsTests.TheCaseOfASelectionIsChanged;
begin
  Open('a.pas', ThreeLines);
  AssertFalse('nothing is selected',
    Item('&Edit > Lines > Uppercase').Enabled);
  Editor.DoCaretSingle(4, 0, 0, 0);
  Item('&Edit > Lines > Uppercase').Click;
  AssertEquals('UNIT a;'#10'begin'#10'end.'#10, EditorText);
  Item('&Edit > Lines > Lowercase').Click;
  AssertEquals(ThreeLines, EditorText);
end;

procedure TMainFormCommandsTests.RecentFilesAreOffered;
var
  Newest: string;
begin
  Open('older.pas', ThreeLines);
  Open('a.pas', ThreeLines);
  Open('b & c.pas', ThreeLines);
  Newest := Root + 'b && c.pas|' + Root + 'a.pas|' + Root + 'older.pas|';
  AssertEquals('the last one first', Newest,
    Copy(ItemsOf('&File > Open Recent'), 1, Length(Newest)));
  Item('&File > Open Recent').Items[1].Click;
  AssertEquals('it opens', Root + 'a.pas', Form.Controller.Document.Path);
end;

procedure TMainFormCommandsTests.FindCountsAndGoesBothWays;
begin
  Open('a.txt', 'one two'#10'two TWO'#10'twofold'#10);
  Put(1, 1);
  Item('&Search > Find...').Click;
  FindBar.FindEdit.Text := 'two';
  FindBar.FindEdit.OnChange(FindBar.FindEdit);
  AssertEquals('all are counted', '4 found', FindBar.CountLabel.Caption);
  Press(VK_F3, []);
  AssertEquals('1 of 4', FindBar.CountLabel.Caption);
  AssertEquals('the match is selected', 'two',
    UTF8Encode(Editor.TextSelected));
  Press(VK_F3, []);
  AssertEquals('2 of 4', FindBar.CountLabel.Caption);
  Press(VK_F3, [ssShift]);
  Press(VK_F3, [ssShift]);
  AssertEquals('around the top', '4 of 4', FindBar.CountLabel.Caption);
  FindBar.CaseButton.Down := True;
  FindBar.CaseButton.OnClick(FindBar.CaseButton);
  AssertEquals('with its case', '3 of 3', FindBar.CountLabel.Caption);
  FindBar.WordButton.Down := True;
  FindBar.WordButton.OnClick(FindBar.WordButton);
  AssertEquals('as a word', '2 found', FindBar.CountLabel.Caption);
  FindBar.FindEdit.Text := 'nowhere';
  FindBar.FindEdit.OnChange(FindBar.FindEdit);
  AssertEquals('No results', FindBar.CountLabel.Caption);
end;

procedure TMainFormCommandsTests.ReplacingAllIsOneStep;
begin
  Open('a.txt', 'a a'#10'b'#10'a'#10);
  Press(VK_R, [ssCtrl]);
  AssertTrue('the second row is shown', FindBar.ReplaceRow.Visible);
  FindBar.FindEdit.Text := 'a';
  FindBar.ReplaceEdit.Text := 'long';
  FindBar.ReplaceAll;
  AssertEquals('long long'#10'b'#10'long'#10, EditorText);
  AssertEquals('3 replaced', FindBar.CountLabel.Caption);
  Form.ActiveControl := Editor;
  Item('&Edit > Undo').Click;
  AssertEquals('one undo', 'a a'#10'b'#10'a'#10, EditorText);
end;

procedure TMainFormCommandsTests.ReplaceGoesOnToTheNextMatch;
begin
  Open('a.txt', 'a a a'#10);
  Put(1, 1);
  Press(VK_R, [ssCtrl]);
  FindBar.FindEdit.Text := 'a';
  FindBar.ReplaceEdit.Text := 'aa';
  FindBar.ReplaceCurrent;
  AssertEquals('the first press finds', 'a a a'#10, EditorText);
  FindBar.ReplaceCurrent;
  AssertEquals('the second replaces', 'aa a a'#10, EditorText);
  AssertEquals('and goes on behind what it wrote', 3,
    Editor.Carets[0].EndX);
  FindBar.ReplaceCurrent;
  AssertEquals('aa aa a'#10, EditorText);
end;

procedure TMainFormCommandsTests.TheFindBarClosesWithEscape;
begin
  Open('a.pas', ThreeLines);
  Press(VK_F, [ssCtrl]);
  AssertTrue('open', FindBar.Visible);
  AssertFalse('for finding only', FindBar.ReplaceRow.Visible);
  Form.ActiveControl := Editor;
  Press(VK_ESCAPE, []);
  AssertFalse('closed', FindBar.Visible);
end;

procedure TMainFormCommandsTests.PickLine(const AText: string);
var
  Query: TTyEdit;
begin
  Press(VK_G, [ssCtrl]);
  AssertTrue('the box opens', Form.QuickPickListForTest = qplGoToLine);
  Query := FindOwnedComponent(Form, 'QueryEdit') as TTyEdit;
  Query := (Form.FindComponent('QuickPickFrame') as TWinControl).FindComponent(
    'QueryEdit') as TTyEdit;
  Query.Text := AText;
  Form.InvokeQuickPickItemForTest(AText);
end;

procedure TMainFormCommandsTests.GoToLineAsksForALine;
begin
  Open('a.pas', ThreeLines);
  PickLine('2:3');
  AssertEquals('the line', 1, Editor.Carets[0].PosY);
  AssertEquals('the column', 2, Editor.Carets[0].PosX);
  PickLine('99');
  AssertEquals('a line that is not there moves nothing', 1,
    Editor.Carets[0].PosY);
  AssertEquals('Type a line number between 1 and 4.',
    Form.QuickPickTitlesForTest[0]);
end;

procedure TMainFormCommandsTests.BackReturnsFromAJump;
begin
  Open('a.pas', ThreeLines);
  AssertFalse('no jump yet', Item('&Search > Back').Enabled);
  Put(1, 3);
  PickLine('3');
  AssertEquals(2, Editor.Carets[0].PosY);
  Press(VK_LEFT, [ssAlt]);
  AssertEquals('back at the line', 0, Editor.Carets[0].PosY);
  AssertEquals('and column', 2, Editor.Carets[0].PosX);
  Item('&Search > Forward').Click;
  AssertEquals('and forward again', 2, Editor.Carets[0].PosY);
end;

procedure TMainFormCommandsTests.BackLeavesTheDesign;
begin
  MakeFile('b.lfm', SampleLfm);
  Open('b.pas', 'unit b;'#10'{$R *.lfm}'#10'end.'#10);
  PickLine('3');
  ModuleSwitch.ItemIndex := 1;
  Form.Poll;
  AssertTrue(Form.EditorTabs[Form.EditorTabs.Active].View = mvDesign);
  Press(VK_LEFT, [ssAlt]);
  Form.Poll;
  AssertTrue('the line can be seen',
    Form.EditorTabs[Form.EditorTabs.Active].View = mvCode);
  AssertEquals(0, Editor.Carets[0].PosY);
end;

procedure TMainFormCommandsTests.ProblemsAreVisitedInTurn;
begin
  Open('a.pas', ThreeLines);
  AssertFalse('none yet', Item('&Search > Next Problem').Enabled);
  Form.StageOutputLineForTest(Root + 'a.pas(1,3) Error: first');
  Form.StageOutputLineForTest(Root + 'a.pas(3,2) Error: second');
  Form.Poll;
  Item('&Search > Next Problem').Click;
  AssertEquals('the first', 0, Editor.Carets[0].PosY);
  Press(VK_F8, [ssCtrl]);
  AssertEquals('the second', 2, Editor.Carets[0].PosY);
  Press(VK_F8, [ssCtrl]);
  AssertEquals('and around', 0, Editor.Carets[0].PosY);
  Press(VK_F8, [ssCtrl, ssShift]);
  AssertEquals('and back', 2, Editor.Carets[0].PosY);
end;

procedure TMainFormCommandsTests.SaveAsGivesTheTabItsNewName;
begin
  Open('a.pas', ThreeLines);
  FDialogs.AcceptSavePath(Root + 'other.pas');
  Item('&File > Save As...').Click;
  AssertTrue('written', FileExists(Root + 'other.pas'));
  AssertEquals('one tab', 1, Form.EditorTabs.Count);
  AssertEquals('with the new name', Root + 'other.pas',
    Form.EditorTabs[0].Path);
end;

procedure TMainFormCommandsTests.SaveAsTakesTheFormAlong;
begin
  MakeFile('a.lfm', SampleLfm);
  Open('a.pas', 'unit a;'#10'{$R *.lfm}'#10'end.'#10);
  ModuleSwitch.ItemIndex := 2;
  Form.Poll;
  ModuleSwitch.ItemIndex := 0;
  Form.Poll;
  FDialogs.AcceptSavePath(Root + 'other.pas');
  Item('&File > Save As...').Click;
  AssertEquals('one tab', 1, Form.EditorTabs.Count);
  AssertEquals(Root + 'other.pas', Form.EditorTabs[0].Path);
  AssertEquals('with its form', Root + 'other.lfm',
    Form.EditorTabs[0].FormPath);
  AssertEquals('unit other;'#10'{$R *.lfm}'#10'end.'#10, EditorText);
  AssertEquals(SampleLfm, ReadTestFile(Root + 'other.lfm'));
end;

procedure TMainFormCommandsTests.ShiftTabUnindentsTheSelection;
begin
  Open('a.txt', '    one'#10'    two'#10);
  Editor.DoCaretSingle(0, 2, 0, 0);
  Press(VK_TAB, [ssShift]);
  AssertTrue('the key does something', FTaken);
  AssertEquals('  one'#10'  two'#10, EditorText);
end;

procedure TMainFormCommandsTests.TheFindBarGoesWithTheCode;
begin
  Open('a.txt', 'a a'#10);
  Press(VK_R, [ssCtrl]);
  AssertTrue(FindBar.Visible);
  AssertTrue(Command('workbench.designerpackages').Enabled);
  Form.Commands.Run('workbench.designerpackages');
  Form.Poll;
  AssertFalse('it is not there without its text', FindBar.Visible);
  AssertFalse('nor can it be opened', Command('workbench.replace').Enabled);
  MakeFile('b.lfm', SampleLfm);
  Open('b.pas', 'unit b;'#10'{$R *.lfm}'#10'end.'#10);
  AssertTrue(Command('workbench.replace').Enabled);
  Press(VK_R, [ssCtrl]);
  ModuleSwitch.ItemIndex := 1;
  Form.Poll;
  AssertFalse('nor beside a design', FindBar.Visible);
  AssertFalse(Command('workbench.replace').Enabled);
  AssertFalse(Command('workbench.gotoline').Enabled);
  AssertFalse(Command('workbench.rename').Enabled);
end;

procedure TMainFormCommandsTests.CommandsFollowTheViewWithTheFocus;
var
  Second: TATSynEdit;
begin
  Form.Show;
  Open('a.pas', 'unit a;'#10'one two'#10'begin'#10'end.'#10);
  Item('&View > Editor > Split Editor').Click;
  Form.Poll;
  Second := Form.FindComponent('SecondEditor') as TATSynEdit;
  AssertTrue('two views', Second.Visible);
  Put(1, 1);
  Form.ActiveControl := Second;
  Second.DoCaretSingle(0, 2);
  Press(VK_F5, []);
  AssertEquals('one breakpoint', 1,
    Length(Form.Controller.BreakpointLines(Root + 'a.pas')));
  AssertEquals('where the caret is', 3,
    Form.Controller.BreakpointLines(Root + 'a.pas')[0]);
  Second.DoCaretSingle(7, 1, 4, 1);
  Press(VK_F, [ssCtrl]);
  AssertEquals('what is selected there is looked for', 'two',
    FindBar.FindEdit.Text);
  FindBar.Step(True);
  AssertEquals('and found there', 'two', UTF8Encode(Second.TextSelected));
  AssertEquals('the other view stays', 0, Editor.Carets[0].PosY);
  Press(VK_ESCAPE, []);
  FindBar.CloseBar;
  Form.Poll;
  AssertTrue('the focus goes back to it', Form.ActiveControl = Second);
end;

procedure TMainFormCommandsTests.AltGrTypes;
var
  Before, State: TKeyboardState;
begin
  Open('a.pas', ThreeLines);
  GetKeyboardState(Before);
  State := Before;
  State[VK_RMENU] := $80;
  SetKeyboardState(State);
  try
    Press(VK_I, [ssCtrl, ssAlt]);
    AssertFalse('the key goes on to the text', FTaken);
  finally
    SetKeyboardState(Before);
  end;
  Press(VK_I, [ssCtrl, ssAlt]);
  AssertTrue('Ctrl and Alt are a shortcut', FTaken);
end;

procedure TMainFormCommandsTests.AFileOfMixedLineEndsSaysWhyItIsNotSaved;
begin
  Open('a.txt', 'one'#13#10'two'#10'three'#13#10);
  Form.Controller.CommitDocumentEdit(Form.Controller.Document,
    'other'#13#10'two'#10'three'#13#10);
  AssertTrue('it is changed', Form.Controller.Document.Modified);
  FDialogs.Messages.Clear;
  Press(VK_S, [ssCtrl]);
  AssertEquals('the reason is told', 1, FDialogs.Messages.Count);
  AssertTrue(FDialogs.Messages.Text,
    Pos('line ending', LowerCase(FDialogs.Messages.Text)) > 0);
end;

procedure TMainFormCommandsTests.WrappingAtTheMarginIsSwitchedOff;
begin
  Open('a.txt', 'one'#10);
  Form.Preferences.Put(PrefWrap, WrapAtMargin);
  AssertTrue('it is on', Item('&View > Editor > Wrap Long Lines').Checked);
  Item('&View > Editor > Wrap Long Lines').Click;
  AssertEquals(WrapOff, Form.Preferences.Value(PrefWrap));
  Item('&View > Editor > Wrap Long Lines').Click;
  AssertEquals(WrapAtWindow, Form.Preferences.Value(PrefWrap));
end;

procedure TMainFormCommandsTests.EveryCaretCommentsItsLine;
begin
  Open('a.pas', 'one'#10'two'#10'three'#10#10'five'#10);
  Editor.DoCaretSingle(0, 0);
  Editor.Carets.Add(1, 2, 3, 2);
  Editor.Carets.Add(2, 2);
  Press(VK_LCL_SLASH, [ssCtrl]);
  AssertEquals('// one'#10'two'#10'// three'#10#10'five'#10, EditorText);
  Item('&Edit > Undo').Click;
  AssertEquals('one step', 'one'#10'two'#10'three'#10#10'five'#10,
    EditorText);
  Press(VK_S, [ssCtrl]);
  Put(4, 1);
  Press(VK_LCL_SLASH, [ssCtrl]);
  AssertFalse('an empty line changes nothing',
    Form.Controller.Document.Modified);
end;

procedure TMainFormCommandsTests.TheFindBarIsNotHiddenByItsOwnButton;
begin
  Open('a.txt', 'one'#10);
  Press(VK_F, [ssCtrl]);
  FindBar.CloseButton.OnClick(FindBar.CloseButton);
  AssertTrue('the button is still in its event', FindBar.Visible);
  Form.Poll;
  AssertFalse('then the bar goes', FindBar.Visible);
end;

procedure TMainFormCommandsTests.SaveAllSavesEveryFile;
begin
  Open('a.pas', ThreeLines);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  Open('b.pas', ThreeLines);
  Editor.TextInsertAtCarets('{y}', False, False, False);
  Press(VK_S, [ssCtrl, ssShift]);
  AssertEquals('{x}' + ThreeLines, ReadTestFile(Root + 'a.pas'));
  AssertEquals('{y}' + ThreeLines, ReadTestFile(Root + 'b.pas'));
end;

procedure TMainFormCommandsTests.CloseAllAsksForWhatIsUnsaved;
begin
  Open('a.pas', ThreeLines);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  Open('b.pas', ThreeLines);
  FDialogs.UnsavedChoice := tucCancel;
  Item('&File > Close All').Click;
  AssertEquals('the unsaved one stays', 1, Form.Controller.Documents.Count);
  FDialogs.UnsavedChoice := tucDiscard;
  Item('&File > Close All').Click;
  AssertEquals('until it may go', 0, Form.Controller.Documents.Count);
end;

procedure TMainFormCommandsTests.AFileJoinsAndLeavesTheProject;
var
  Before: string;
begin
  OpenTool;
  Before := ProjectText;
  AssertFalse('the program is in it already',
    Item('&Project > Add File to Project').Enabled);
  AssertFalse('and stays in it',
    Item('&Project > Remove File from Project').Enabled);
  WriteTestFile(ToolFile('Extra.Part.pas'),
    'unit Extra.Part;'#10'interface'#10'implementation'#10'end.'#10);
  AssertTrue(Form.OpenDocument(ToolFile('Extra.Part.pas')));
  Form.Poll;
  Press(VK_F11, [ssShift]);
  AssertTrue('the project lists it',
    Pos('<Filename Value="Extra.Part.pas"/>', ProjectText) > 0);
  AssertTrue('the program names it', Pos('Extra.Part;',
    ReadTestFile(Form.Controller.Project.MainUnitPath)) > 0);
  Item('&Project > Remove File from Project').Click;
  AssertEquals('and both are as they were', Before, ProjectText);
  AssertTrue('the file stays', FileExists(ToolFile('Extra.Part.pas')));
end;

procedure TMainFormCommandsTests.ClosingAProjectClosesItsFiles;
begin
  AssertFalse('there is none', Item('&File > Close Project').Enabled);
  OpenTool;
  AssertTrue('the program is open', Form.Controller.Documents.Count > 0);
  Item('&File > Close Project').Click;
  AssertNull('the project has gone', Form.Controller.Project);
  AssertEquals('with its files', 0, Form.Controller.Documents.Count);
  Form.Poll;
end;

procedure TMainFormCommandsTests.ModesAndPlatformsAreInTheProjectMenu;
begin
  AssertEquals('without a project', '(None)|',
    ItemsOf('&Project > Build Mode'));
  OpenTool;
  AssertEquals('*Debug|Release|', ItemsOf('&Project > Build Mode'));
  Item('&Project > Build Mode > Release').Click;
  AssertEquals('Debug|*Release|', ItemsOf('&Project > Build Mode'));
  AssertTrue('the platform of this machine is one', Pos('*',
    ItemsOf('&Project > Target Platform')) > 0);
end;

procedure TMainFormCommandsTests.TheToolWindowsAreMarkedWhenShown;
begin
  Form.Show;
  Item('&View > Projects').Click;
  AssertTrue('Projects is shown', Item('&View > Projects').Checked);
  AssertFalse('Explorer is not', Item('&View > Explorer').Checked);
  Item('&View > Problems').Click;
  AssertTrue(Item('&View > Problems').Checked);
  AssertFalse('the designer''s windows wait for a design',
    Item('&View > Object Inspector').Enabled);
  Item('&View > Appearance > Side Bar').Click;
  AssertFalse('the side bar is closed',
    Item('&View > Appearance > Side Bar').Checked);
end;

procedure TMainFormCommandsTests.ExitClosesTheWindow;
begin
  Form.Show;
  Item('&File > Exit').Click;
  AssertTrue('not inside the click', Form.Visible);
  Form.Poll;
  AssertFalse('but right after it', Form.Visible);
end;

initialization
  RegisterTest(TMainFormCommandsTests);

end.
