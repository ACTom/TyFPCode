unit test_mainform_editordesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LCLType, fpcunit, testregistry, ATSynEdit,
  test_window_support;

type
  TMainFormEditorDeskTests = class(TTyCommandWindowTestCase)
  private
    function BookmarkTitles: string;
    function BookmarksShow: Boolean;
    function BreakpointsOf(const AName: string): string;
    function FoldsAreHere: Boolean;
    function HiddenLines: string;
    function StatusOfEncoding: string;
    procedure OpenUnit(const AName: string = 'a.pas');
  protected
    procedure TearDown; override;
  published
    procedure ARoutineFoldsAndOpens;
    procedure FoldsStayWhenTheTextAboveChanges;
    procedure FoldsComeBackWithTheTab;
    procedure AJumpOpensTheFold;
    procedure FoldRoutinesLeavesTheDeclarationsOpen;
    procedure FoldingCanBeSwitchedOff;
    procedure ASplitEditorFoldsByItself;
    procedure ABookmarkMovesWithItsLine;
    procedure ANumberGoesToItsFile;
    procedure TheExplorerListsTheBookmarks;
    procedure BreakpointsMoveWithTheirLines;
    procedure MarksAndEncodingsComeBackAfterARestart;
    procedure TheEncodingIsShownAndChanged;
    procedure ReopeningReadsTheSameBytesAnotherWay;
    procedure TheSignsStayWhenTheTextIsReplaced;
    procedure ReopeningAsksForUnsavedChanges;
    procedure LineEndingsAreChanged;
    procedure ALostCharacterKeepsTheOldEncoding;
    procedure OnlyChangedLinesHaveASign;
  end;

implementation

uses
  Forms, ATStringProc, tyControls.ExPanel, tyfpcode.app.controller, tyfpcode.app.preferences,
  tyfpcode.core.encodings, tyfpcode.core.linemarks,
  tyfpcode.ui.editormarks, test_support;

const
  SampleUnit = 'unit a;'#10 + 'interface'#10 + 'implementation'#10 +
    'procedure One;'#10 + 'begin'#10 + '  Writeln(1);'#10 + 'end;'#10 +
    'procedure Two;'#10 + 'begin'#10 + '  Writeln(2);'#10 + 'end;'#10 +
    'end.'#10;

procedure TMainFormEditorDeskTests.OpenUnit(const AName: string);
begin
  Open(AName, SampleUnit);
  PollFor('folds are found', @FoldsAreHere);
end;

function TMainFormEditorDeskTests.FoldsAreHere: Boolean;
begin
  Result := (Editor.Fold.Count > 0) and Form.EditorDesk.Folds.IsCurrent;
end;

function TMainFormEditorDeskTests.HiddenLines: string;
var
  Line: Integer;
begin
  Result := '';
  for Line := 0 to Editor.Strings.Count - 1 do
    if Editor.IsLineFolded(Line) then
      Result := Result + IntToStr(Line + 1) + ' ';
  Result := Trim(Result);
end;

function TMainFormEditorDeskTests.BookmarkTitles: string;
begin
  Form.Poll;
  Result := string.Join('|', Form.EditorDesk.BookmarksFrame.Titles);
end;

function TMainFormEditorDeskTests.BookmarksShow: Boolean;
begin
  Result := Form.EditorDesk.BookmarksFrame.BookmarksList.Visible and
    not (Form.EditorDesk.BookmarksFrame.Parent as TTyExPanel).Collapsed;
end;

function TMainFormEditorDeskTests.BreakpointsOf(const AName: string): string;
var
  Line: Integer;
begin
  Form.Poll;
  Result := '';
  for Line in Form.Controller.BreakpointLines(Root + AName) do
    Result := Result + IntToStr(Line) + ' ';
  Result := Trim(Result);
end;

function TMainFormEditorDeskTests.StatusOfEncoding: string;
begin
  Result := Form.StatusItemText(siEncoding);
end;

procedure TMainFormEditorDeskTests.TearDown;
begin
  SetFallbackCodePage(0);
  inherited TearDown;
end;

procedure TMainFormEditorDeskTests.ARoutineFoldsAndOpens;
begin
  OpenUnit;
  AssertEquals('nothing is folded', '', HiddenLines);
  Put(6, 3);
  Run('editor.fold');
  AssertEquals('the block is folded', '6 7', HiddenLines);
  AssertEquals('the caret is on its first line', 4,
    Editor.Carets[0].PosY);
  Run('editor.fold');
  AssertEquals('then the routine', '5 6 7', HiddenLines);
  AssertEquals('the caret is on its heading', 3, Editor.Carets[0].PosY);
  Run('editor.unfold');
  AssertEquals('the block is still folded', '6 7', HiddenLines);
  Run('editor.unfoldall');
  AssertEquals('all is open', '', HiddenLines);
end;

procedure TMainFormEditorDeskTests.FoldsStayWhenTheTextAboveChanges;
begin
  ShowWindow;
  OpenUnit;
  Put(8);
  Run('editor.fold');
  AssertEquals('the second routine is folded', '9 10 11', HiddenLines);
  Put(2);
  Editor.TextInsertAtCarets('uses Classes;'#10, False, False, False);
  AssertEquals('the text has a line more', 14, Editor.Strings.Count);
  PollFor('folds are found again', @FoldsAreHere);
  AssertEquals('the routine is folded where it is now', '10 11 12',
    HiddenLines);
  Picture('folds');
end;

procedure TMainFormEditorDeskTests.FoldsComeBackWithTheTab;
begin
  OpenUnit;
  Put(4);
  Run('editor.fold');
  Form.Poll;
  Open('b.pas', 'unit b;'#10'end.'#10);
  Form.Poll;
  AssertEquals('the other file has no fold', '', HiddenLines);
  Form.OpenDocument(Root + 'a.pas');
  Form.Poll;
  PollFor('folds are found', @FoldsAreHere);
  AssertEquals('the routine is still folded', '5 6 7', HiddenLines);
  Run('editor.unfoldall');
  AssertEquals('and opens', '', HiddenLines);
end;

procedure TMainFormEditorDeskTests.AJumpOpensTheFold;
begin
  OpenUnit;
  Run('editor.foldall');
  AssertTrue('line 10 is hidden', Pos('10', HiddenLines) > 0);
  AssertTrue('the jump', Form.Controller.NavigateToLocation(Root + 'a.pas',
    10, 3));
  Form.Poll;
  AssertEquals('the caret is there', 9, Editor.Carets[0].PosY);
  AssertFalse('the line can be seen', Editor.IsLineFolded(9));
end;

procedure TMainFormEditorDeskTests.FoldRoutinesLeavesTheDeclarationsOpen;
begin
  OpenUnit;
  Run('editor.foldroutines');
  AssertEquals('both bodies are hidden', '5 6 7 9 10 11', HiddenLines);
end;

procedure TMainFormEditorDeskTests.FoldingCanBeSwitchedOff;
begin
  OpenUnit;
  Run('editor.foldroutines');
  Form.Preferences.Put(PrefFolding, 'False');
  Form.Poll;
  AssertEquals('all lines are shown', '', HiddenLines);
  AssertFalse('there is no sign', Editor.OptFoldEnabled);
  AssertFalse('the command says so', Command('editor.fold').Enabled);
  Form.Preferences.Put(PrefFolding, 'True');
  PollFor('folds are found', @FoldsAreHere);
end;

procedure TMainFormEditorDeskTests.ASplitEditorFoldsByItself;
var
  Second: TATSynEdit;
begin
  OpenUnit;
  Put(4);
  Run('editor.fold');
  Run('workbench.split');
  Form.Poll;
  Second := Form.FindComponent('SecondEditor') as TATSynEdit;
  PollFor('folds are found', @FoldsAreHere);
  AssertTrue('the second has folds of its own', Second.Fold.Count > 0);
  AssertFalse('but is open', Second.IsLineFolded(5));
  AssertTrue('the first stays folded', Editor.IsLineFolded(5));
end;

procedure TMainFormEditorDeskTests.ABookmarkMovesWithItsLine;
begin
  OpenUnit;
  Put(6);
  Press(VK_F11, [ssCtrl]);
  AssertTrue('the key is taken', Taken);
  AssertEquals('the line is marked', 'a.pas, line 6: Writeln(1);',
    BookmarkTitles);
  AssertEquals('the gutter shows it', EditorMarkBookmark,
    Editor.Strings.Bookmarks[Editor.Strings.Bookmarks.Find(5)]^.Data.Kind);
  Put(1);
  Editor.TextInsertAtCarets('{a}'#10'{b}'#10, False, False, False);
  AssertEquals('it moves', 'a.pas, line 8: Writeln(1);', BookmarkTitles);
  AssertTrue('and its sign',
    Editor.Strings.Bookmarks.Find(7) >= 0);
  AssertEquals('there is one sign', 1, Editor.Strings.Bookmarks.Count);
  Put(8);
  Run('workbench.bookmark.toggle');
  AssertEquals('it goes', '', BookmarkTitles);
end;

procedure TMainFormEditorDeskTests.ANumberGoesToItsFile;
begin
  OpenUnit;
  Put(6);
  Press(Ord('3'), [ssCtrl, ssShift]);
  AssertEquals('it has a number', 'a.pas, line 6  -  number 3: Writeln(1);',
    BookmarkTitles);
  Open('b.pas', 'unit b;'#10'end.'#10);
  AssertFalse('another number is not set',
    Command('workbench.bookmark.go4').Enabled);
  Press(Ord('3'), [ssCtrl]);
  AssertTrue('the key is taken', Taken);
  AssertEquals('the file is shown', Root + 'a.pas',
    Form.Controller.Document.Path);
  AssertEquals('at the line', 5, Editor.Carets[0].PosY);
  Run('workbench.back');
  AssertEquals('Back returns', Root + 'b.pas',
    Form.Controller.Document.Path);
end;

procedure TMainFormEditorDeskTests.TheExplorerListsTheBookmarks;
var
  Pressed: Word;
begin
  ShowWindow;
  OpenUnit;
  Put(4);
  Run('workbench.bookmark.toggle');
  Put(8);
  Run('workbench.bookmark.set7');
  Run('workbench.debug.togglebreakpoint');
  Put(10);
  Run('workbench.debug.togglebreakpoint');
  Run('workbench.bookmarks');
  Form.Poll;
  Application.ProcessMessages;
  Picture('bookmarks');
  with Form.EditorDesk.BookmarksFrame do
  begin
    AssertTrue('the section is open', BookmarksShow);
    AssertEquals('both are listed', 2, BookmarksList.ItemCount);
    BookmarksList.ItemIndex := 0;
    Pressed := VK_RETURN;
    BookmarksList.OnKeyDown(BookmarksList, Pressed, []);
    AssertEquals('Enter goes there', 3, Editor.Carets[0].PosY);
    BookmarksList.ItemIndex := 1;
    Pressed := VK_DELETE;
    BookmarksList.OnKeyDown(BookmarksList, Pressed, []);
  end;
  AssertEquals('Del removes', 'a.pas, line 4: procedure One;',
    BookmarkTitles);
  Run('workbench.bookmark.clear');
  AssertEquals('all are gone', '', BookmarkTitles);
  AssertTrue('and it says so',
    Form.EditorDesk.BookmarksFrame.NoBookmarks.Visible);
end;

procedure TMainFormEditorDeskTests.BreakpointsMoveWithTheirLines;
begin
  OpenUnit;
  Put(6);
  Run('workbench.debug.togglebreakpoint');
  Put(1);
  Editor.TextInsertAtCarets('{a}'#10, False, False, False);
  AssertEquals('the breakpoint is with its line', '7',
    BreakpointsOf('a.pas'));
  AssertTrue('and its sign', Editor.Strings.Bookmarks.Find(6) >= 0);
end;

procedure TMainFormEditorDeskTests.MarksAndEncodingsComeBackAfterARestart;
begin
  SetFallbackCodePage(CodePageGbk);
  Open('big5.pas', '// '#$A4#$A4#10'unit big5;'#10);
  Put(2);
  Run('workbench.bookmark.toggle');
  Run('workbench.debug.togglebreakpoint');
  Run('workbench.encoding');
  Pick('reopen:cp950');
  AssertEquals('it is read as Big5', 'Big5', StatusOfEncoding);
  Restart;
  SetFallbackCodePage(CodePageGbk);
  AssertTrue('the file opens', Form.OpenDocument(Root + 'big5.pas'));
  Form.Poll;
  AssertEquals('it is still read as Big5', 'Big5', StatusOfEncoding);
  AssertTrue('with its letter', Pos(UTF8Encode(UnicodeString(#$4E2D)),
    EditorText) > 0);
  AssertEquals('the bookmark', 'big5.pas, line 2: unit big5;',
    BookmarkTitles);
  AssertEquals('the breakpoint', '2', BreakpointsOf('big5.pas'));
end;

procedure TMainFormEditorDeskTests.TheEncodingIsShownAndChanged;
var
  Path: string;
begin
  Form.Preferences.Put(PrefEncoding, 'cp936');
  Path := Root + 'gbk.pas';
  Open('gbk.pas', '// '#$D6#$D0#10);
  AssertEquals('the encoding is shown', 'GBK', StatusOfEncoding);
  AssertEquals('nobody complains', 0, Dialogs.Messages.Count);
  Form.ClickStatusItemForTest(siEncoding);
  AssertTrue('the list offers both ways: ' + PickTitles,
    (Pos('Reopen with Big5|', PickTitles) > 0) and
    (Pos('Save with UTF-8|', PickTitles) > 0));
  Pick('save:utf-8');
  AssertEquals('the new one is shown', 'UTF-8', StatusOfEncoding);
  AssertEquals('the file is written', 0, CompareByte(
    ReadTestFile(Path)[1], PAnsiChar('// '#$E4#$B8#$AD#10)^, 7));
  AssertFalse('it is saved', Form.Controller.Document.Modified);
  Form.Preferences.Put(PrefEncoding, EncodingAsSystem);
end;

procedure TMainFormEditorDeskTests.ReopeningReadsTheSameBytesAnotherWay;
begin
  SetFallbackCodePage(CodePageGbk);
  Open('a.txt', #$A4#$A4);
  Run('workbench.encoding');
  Pick('reopen:utf-8');
  AssertEquals('a way that fits nothing is refused', 'The file is not ' +
    'UTF-8.', Dialogs.Messages[Dialogs.Messages.Count - 1]);
  AssertEquals('and changes nothing', 'GBK', StatusOfEncoding);
  Run('workbench.encoding');
  Pick('reopen:cp950');
  AssertEquals('the letter is another', UTF8Encode(UnicodeString(#$4E2D)),
    UTF8Encode(Editor.Text));
  AssertFalse('nothing is to be saved', Form.Controller.Document.Modified);
end;

procedure TMainFormEditorDeskTests.TheSignsStayWhenTheTextIsReplaced;
begin
  SetFallbackCodePage(CodePageGbk);
  Open('a.txt', #$A4#$A4#10'two'#10'three');
  Put(2);
  Press(VK_F11, [ssCtrl]);
  Form.Poll;
  AssertTrue('the line has its sign', Editor.Strings.Bookmarks.Find(1) >= 0);
  Run('workbench.encoding');
  Pick('reopen:cp950');
  Form.Poll;
  AssertEquals('it is another text', UTF8Encode(UnicodeString(#$4E2D)),
    UTF8Encode(Editor.Strings.Lines[0]));
  AssertTrue('and still has the sign',
    Editor.Strings.Bookmarks.Find(1) >= 0);
end;

procedure TMainFormEditorDeskTests.ReopeningAsksForUnsavedChanges;
begin
  SetFallbackCodePage(CodePageGbk);
  Open('a.txt', #$A4#$A4);
  Put(1);
  Editor.TextInsertAtCarets('x', False, False, False);
  Dialogs.ConfirmAnswer := False;
  Run('workbench.encoding');
  Pick('reopen:cp950');
  AssertEquals('it asks', 1, Dialogs.ConfirmPrompts);
  AssertEquals('No keeps the text', 'GBK', StatusOfEncoding);
  Dialogs.ConfirmAnswer := True;
  Run('workbench.encoding');
  Pick('reopen:cp950');
  AssertEquals('Yes drops the change', UTF8Encode(UnicodeString(#$4E2D)),
    UTF8Encode(Editor.Text));
end;

procedure TMainFormEditorDeskTests.LineEndingsAreChanged;
begin
  Open('a.txt', 'a'#13#10'b'#10);
  AssertEquals('they are mixed', 'Mixed',
    Copy(Form.StatusItemText(siLineEnding), 1, 5));
  Form.ClickStatusItemForTest(siLineEnding);
  Pick('line:lf');
  AssertEquals('they are settled', 'LF', Form.StatusItemText(siLineEnding));
  Run('workbench.save');
  AssertEquals('and written', 'a'#10'b'#10, ReadTestFile(Root + 'a.txt'));
end;

procedure TMainFormEditorDeskTests.ALostCharacterKeepsTheOldEncoding;
begin
  Open('a.txt', #$E4#$B8#$AD);
  Run('workbench.encoding');
  Pick('save:cp1252');
  AssertTrue('the reason is told: ' + Dialogs.Messages.Text,
    Pos('Windows-1252 has no character', Dialogs.Messages.Text) > 0);
  AssertEquals('the encoding stays', 'UTF-8', StatusOfEncoding);
  AssertEquals('so does the file', 3, Length(ReadTestFile(Root + 'a.txt')));
  AssertFalse('nothing is left to save', Form.Controller.Document.Modified);
end;

procedure TMainFormEditorDeskTests.OnlyChangedLinesHaveASign;

  function States: string;
  var
    Line: Integer;
  begin
    Result := '';
    for Line := 0 to 3 do
      Result := Result + IntToStr(Ord(Editor.Strings.LinesState[Line]));
  end;

begin
  Open('a.pas', SampleUnit);
  AssertEquals('a file just opened has none', '0000', States);
  Put(2);
  Editor.TextInsertAtCarets('{x}', False, False, False);
  Form.Poll;
  AssertEquals('the changed line has one',
    '0' + IntToStr(Ord(TATLineState.Changed)) + '00', States);
  Run('workbench.save');
  Form.Poll;
  AssertEquals('it is another once saved',
    '0' + IntToStr(Ord(TATLineState.Saved)) + '00', States);
end;

initialization
  RegisterTest(TMainFormEditorDeskTests);
end.
