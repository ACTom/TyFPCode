unit test_mainform_codehints;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry, ATSynEdit,
  tyfpcode.lang.protocol, test_controller, test_design_support;

type
  TMainFormCodeHintsTests = class(TTyDesignWindowTestCase)
  private
    FDialogs: TFakeAppDialogs;
    procedure AssertOnTop(AHint: TWinControl);
    function CallShown: Boolean;
    function Editor: TATSynEdit;
    function InfoShown: Boolean;
    function Line(AIndex: Integer): string;
    function ListShown: Boolean;
    function LineOfText(const AText: string): Integer;
    procedure AnswerWith(AKind: TTyLangRequestKind;
      const AItems: TTyLangItems);
    procedure CaretAfter(const AText: string);
    procedure NewLineAfter(const AText: string);
    procedure OpenThings;
    procedure Press(AKey: Word; AShift: TShiftState = []);
    procedure TypeText(const AText: string);
    procedure WaitForCall;
    procedure WaitForInfo;
    procedure WaitForList(const AName: string);
    procedure Wait(AMilliseconds: Integer);
  protected
    procedure SetUp; override;
  published
    procedure TheListOpensByItselfAfterADot;
    procedure TheListOpensAfterALetter;
    procedure KeywordsAreOfferedBeforeTheWorkerAnswers;
    procedure LocalNamesAreThereWithTheFirstLetter;
    procedure TheListOpensWhileOneTypesOn;
    procedure AnAnswerForTheFirstLettersStillCounts;
    procedure TheListStaysClosedInACommentAndAString;
    procedure TheListStaysClosedWhenItIsNotWanted;
    procedure AcceptingARoutineAddsItsBracketsAndShowsItsParameters;
    procedure AcceptingReplacesTheWholeWord;
    procedure AcceptingIsOneUndoStep;
    procedure EnterGoesOnWhenTheWordIsComplete;
    procedure EnterIsNotTakenByAListNobodySaw;
    procedure ASignAcceptsAfterTheUserMovedInTheList;
    procedure ASignAloneAcceptsNothing;
    procedure EscapeKeepsTheListClosedForThatWord;
    procedure ASnippetIsExpanded;
    procedure TabStillExpandsAWholeTrigger;
    procedure ParametersFollowTheCaret;
    procedure OverloadsAreGoneThroughWithTheArrows;
    procedure QuickInfoShowsDeclarationAndComment;
    procedure QuickInfoComesWhenTheMouseRests;
    procedure ASyntaxErrorIsUnderlinedAndExplained;
    procedure ACorrectedErrorIsGone;
    procedure CompleteCodeIsOneUndoStep;
    procedure DeclarationOrBodyGoesBothWays;
    procedure WithoutAProjectTheWordsOfTheFileAreOffered;
    procedure NonAsciiTextBeforeTheCaretDoesNotShiftIt;
    procedure AnotherTabClosesEverything;
    procedure HintsLookRight;
    procedure TheChosenRowStaysWhenTheWorkerAnswers;
    procedure ACutAnswerIsAskedAgainWhenMoreWasTyped;
    procedure HintsFollowTheTextThatScrolls;
    procedure AKeywordInCapitalsIsComplete;
    procedure EveryCaretGetsTheName;
    procedure SuggestSaysWhyThereIsNothing;
    procedure AKeyIsNotKeptWaitingByTheList;
    procedure WithoutAnswersTheWordsOfTheTextAreOffered;
  end;

implementation

uses
  Windows, LCLType, Forms, ATSynEdit_Commands, ATSynEdit_Carets,
  tyfpcode.app.controller,
  tyfpcode.app.completion, tyfpcode.app.preferences, tyfpcode.core.options,
  test_support;

const
  AnswerWithinMs = 30000;
  ThingsUnit =
    'unit things;'#10 +
    #10 +
    'interface'#10 +
    #10 +
    'type'#10 +
    '  TThing = class'#10 +
    '  private'#10 +
    '    FName: string;'#10 +
    '  public'#10 +
    '    { Gives the thing its name. }'#10 +
    '    procedure SetLongName(const AName: string; ACount: Integer);'#10 +
    '    property Name: string read FName;'#10 +
    '  end;'#10 +
    #10 +
    'function Join(A, B: Integer): Integer; overload;'#10 +
    'function Join(const A: string): string; overload;'#10 +
    'procedure Use(AThing: TThing);'#10 +
    #10 +
    'implementation'#10 +
    #10 +
    'function Join(A, B: Integer): Integer;'#10 +
    'begin'#10 +
    '  Result := A + B;'#10 +
    'end;'#10 +
    #10 +
    'function Join(const A: string): string;'#10 +
    'begin'#10 +
    '  Result := A;'#10 +
    'end;'#10 +
    #10 +
    'procedure TThing.SetLongName(const AName: string; ACount: Integer);'#10 +
    'begin'#10 +
    '  FName := AName;'#10 +
    'end;'#10 +
    #10 +
    'procedure Use(AThing: TThing);'#10 +
    'begin'#10 +
    '  AThing.SetLongName('''', 1);'#10 +
    'end;'#10 +
    #10 +
    'end.'#10;
  ThingsProject =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG><ProjectOptions><Version Value="12"/><Units>'#10 +
    '<Unit><Filename Value="demo.lpr"/></Unit>'#10 +
    '<Unit><Filename Value="things.pas"/></Unit>'#10 +
    '</Units></ProjectOptions><CompilerOptions/></CONFIG>'#10;

procedure TMainFormCodeHintsTests.SetUp;
begin
  inherited SetUp;
  FDialogs := TFakeAppDialogs.Create;
  Form.SetDialogsForTest(FDialogs);
  FDialogs.UnsavedChoice := tucDiscard;
  while Form.Controller.Documents.Count > 0 do
    Form.Controller.CloseDocument(Form.Controller.Documents.Count - 1);
end;

function TMainFormCodeHintsTests.Editor: TATSynEdit;
begin
  Result := Form.FindComponent('CodeEditor') as TATSynEdit;
end;

procedure TMainFormCodeHintsTests.OpenThings;
begin
  WriteTestFile(Root + 'demo.lpi', ThingsProject);
  WriteTestFile(Root + 'demo.lpr',
    'program demo;'#10'uses things;'#10'begin'#10'end.'#10);
  WriteTestFile(Root + 'things.pas', ThingsUnit);
  AssertTrue(Form.OpenDocument(Root + 'demo.lpi'));
  AssertTrue(Form.OpenDocument(Root + 'things.pas'));
  Form.Poll;
  Form.ActiveControl := Editor;
end;

function TMainFormCodeHintsTests.LineOfText(const AText: string): Integer;
begin
  for Result := Editor.Strings.Count - 1 downto 0 do
    if Pos(AText, UTF8Encode(Editor.Strings.Lines[Result])) > 0 then
      Exit;
  Result := -1;
end;

function TMainFormCodeHintsTests.Line(AIndex: Integer): string;
begin
  Result := UTF8Encode(Editor.Strings.Lines[AIndex]);
end;

procedure TMainFormCodeHintsTests.CaretAfter(const AText: string);
var
  Index: Integer;
begin
  Index := LineOfText(AText);
  AssertTrue('there is ' + AText, Index >= 0);
  Editor.DoCaretSingle(Pos(AText, Line(Index)) + Length(AText) - 1, Index);
end;

procedure TMainFormCodeHintsTests.NewLineAfter(const AText: string);
begin
  CaretAfter(AText);
  Editor.DoCommand(cCommand_KeyEnd, TATCommandInvoke.Internal);
  Editor.DoCommand(cCommand_KeyEnter, TATCommandInvoke.Internal);
end;

procedure TMainFormCodeHintsTests.TypeText(const AText: string);
var
  Index: Integer;
begin
  for Index := 1 to Length(AText) do
    Editor.DoCommand(cCommand_TextInsert, TATCommandInvoke.Internal,
      UnicodeString(AText[Index]));
end;

procedure TMainFormCodeHintsTests.Press(AKey: Word; AShift: TShiftState);
var
  Pressed: Word;
begin
  Pressed := AKey;
  Form.OnKeyDown(Form, Pressed, AShift);
  if (Pressed = VK_RETURN) and (AShift = []) then
    Editor.DoCommand(cCommand_KeyEnter, TATCommandInvoke.Internal);
end;

procedure TMainFormCodeHintsTests.Wait(AMilliseconds: Integer);
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + QWord(AMilliseconds);
  repeat
    Form.Poll;
    Sleep(10);
  until GetTickCount64 >= Deadline;
end;

function TMainFormCodeHintsTests.ListShown: Boolean;
begin
  Result := Form.Hints.ListOpen;
end;

function TMainFormCodeHintsTests.CallShown: Boolean;
begin
  Result := Form.Hints.Call.Visible;
end;

function TMainFormCodeHintsTests.InfoShown: Boolean;
begin
  Result := Form.Hints.Info.Visible;
end;

procedure TMainFormCodeHintsTests.WaitForList(const AName: string);
var
  Deadline: QWord;
  Names: string;
begin
  Deadline := GetTickCount64 + AnswerWithinMs;
  repeat
    Form.Poll;
    Sleep(10);
    Names := ' ' + string.Join(' ', Form.Hints.List.Titles) + ' ';
  until (Pos(' ' + AName + ' ', Names) > 0) or
    (GetTickCount64 > Deadline);
  AssertTrue(AName + ' is offered:' + Names, Pos(' ' + AName + ' ', Names)
    > 0);
end;

procedure TMainFormCodeHintsTests.WaitForCall;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + AnswerWithinMs;
  while not CallShown and (GetTickCount64 < Deadline) do
    Wait(10);
  AssertTrue('the parameters are shown', CallShown);
end;

procedure TMainFormCodeHintsTests.WaitForInfo;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + AnswerWithinMs;
  while not InfoShown and (GetTickCount64 < Deadline) do
    Wait(10);
  AssertTrue('the name is explained', InfoShown);
end;

procedure TMainFormCodeHintsTests.AnswerWith(AKind: TTyLangRequestKind;
  const AItems: TTyLangItems);
var
  Response: TTyLangResponse;
begin
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.Items := AItems;
  Form.Controller.HandleLanguageResponse(nil, AKind, Response);
  Form.Poll;
end;

procedure TMainFormCodeHintsTests.TheListOpensByItselfAfterADot;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('AThing.');
  AssertFalse('not before typing rests', ListShown);
  WaitForList('SetLongName');
  AssertTrue('only members of the class', Pos('while',
    string.Join(' ', Form.Hints.List.Titles)) = 0);
  TypeText('sln');
  Form.Poll;
  AssertEquals('humps are enough', 'SetLongName',
    Form.Hints.List.Titles[0]);
  AssertTrue('the row tells its declaration', Pos('(const AName: string; ' +
    'ACount: Integer)', Form.Hints.List.DetailLabel.Caption) > 0);
  AssertTrue('and where it is from', Pos('things',
    Form.Hints.List.DetailLabel.Caption) > 0);
end;

procedure TMainFormCodeHintsTests.TheListOpensAfterALetter;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('a');
  WaitForList('AThing');
end;

procedure TMainFormCodeHintsTests.LocalNamesAreThereWithTheFirstLetter;
var
  Since: QWord;
begin
  OpenThings;
  NewLineAfter('FName := AName;');
  Since := GetTickCount64;
  TypeText('A');
  while not ListShown and (GetTickCount64 - Since < 1000) do
    Form.Poll;
  AssertTrue('it does not wait for an answer: ' + IntToStr(
    GetTickCount64 - Since), GetTickCount64 - Since < 100);
  AssertEquals('the parameters come first', 'ACount AName', string.Join(' ',
    Copy(Form.Hints.List.Titles, 0, 2)));
end;

procedure TMainFormCodeHintsTests.TheListOpensWhileOneTypesOn;
var
  Letter: Char;
  Seen: Boolean;
begin
  OpenThings;
  NewLineAfter('FName := AName;');
  Seen := False;
  for Letter in 'ACou' do
  begin
    TypeText(Letter);
    Wait(60);
    Seen := Seen or ListShown;
  end;
  AssertTrue('sixteen letters a second are no reason to hide it', Seen);
end;

procedure TMainFormCodeHintsTests.AnAnswerForTheFirstLettersStillCounts;
var
  Since: QWord;
begin
  OpenThings;
  NewLineAfter('SetLongName(''');
  TypeText('Se');
  WaitForList('SetLength');
  Form.Hints.HideAll;
  NewLineAfter('FName := AName;');
  TypeText('S');
  Since := GetTickCount64;
  while (Pos(' SetLength ', ' ' + string.Join(' ',
    Form.Hints.List.Titles) + ' ') = 0) and
    (GetTickCount64 - Since < 3000) do
  begin
    Wait(30);
    Editor.DoCommand(cCommand_KeyBackspace, TATCommandInvoke.Internal);
    TypeText('S');
  end;
  AssertTrue('typing on does not start all over', GetTickCount64 - Since <
    3000);
end;

procedure TMainFormCodeHintsTests.KeywordsAreOfferedBeforeTheWorkerAnswers;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('whi');
  WaitForList('while');
  AssertEquals('while', Form.Hints.List.Titles[0]);
end;

procedure TMainFormCodeHintsTests.TheListStaysClosedInACommentAndAString;
begin
  OpenThings;
  CaretAfter('Gives the');
  TypeText('whi');
  Wait(300);
  AssertFalse('a comment', ListShown);
  CaretAfter('AThing.SetLongName(''');
  TypeText('whi');
  Wait(300);
  AssertFalse('a string', ListShown);
end;

procedure TMainFormCodeHintsTests.TheListStaysClosedWhenItIsNotWanted;
begin
  OpenThings;
  Form.Preferences.Put(PrefHintCompletion, OptionOff);
  NewLineAfter('AThing.SetLongName(''');
  TypeText('whi');
  Wait(300);
  AssertFalse('not by itself', ListShown);
  Press(VK_SPACE, [ssCtrl]);
  AssertTrue('but when asked', ListShown);
end;

procedure TMainFormCodeHintsTests.
  AcceptingARoutineAddsItsBracketsAndShowsItsParameters;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('AThing.sln');
  WaitForList('SetLongName');
  Wait(200);
  Press(VK_RETURN);
  AssertEquals('  AThing.SetLongName()', Line(Editor.Carets[0].PosY));
  AssertEquals('the caret is between them', 21, Editor.Carets[0].PosX);
  AssertFalse(ListShown);
  WaitForCall;
  AssertEquals('SetLongName(const AName: string; ACount: Integer)',
    Form.Hints.Call.Head);
  AssertTrue('the first one is meant', Pos('<b>const AName: string</b>',
    Form.Hints.Call.HeadLabel.Html) > 0);
end;

procedure TMainFormCodeHintsTests.AcceptingReplacesTheWholeWord;
begin
  OpenThings;
  CaretAfter('AThing.Set');
  Press(VK_SPACE, [ssCtrl]);
  WaitForList('SetLongName');
  Form.Hints.List.MoveSelection(0);
  Press(VK_TAB);
  AssertEquals('nothing is doubled', '  AThing.SetLongName('''', 1);',
    Line(Editor.Carets[0].PosY));
end;

procedure TMainFormCodeHintsTests.AcceptingIsOneUndoStep;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('AThing.sln');
  WaitForList('SetLongName');
  Press(VK_TAB);
  AssertEquals('  AThing.SetLongName()', Line(Editor.Carets[0].PosY));
  Editor.DoCommand(cCommand_Undo, TATCommandInvoke.MenuMain);
  AssertEquals('  AThing.sln', Line(Editor.Carets[0].PosY));
end;

procedure TMainFormCodeHintsTests.EnterGoesOnWhenTheWordIsComplete;
var
  Before: Integer;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('begin');
  Wait(300);
  Before := Editor.Strings.Count;
  Press(VK_RETURN);
  AssertEquals('a new line', Before + 1, Editor.Strings.Count);
  AssertFalse(ListShown);
end;

procedure TMainFormCodeHintsTests.EnterIsNotTakenByAListNobodySaw;
var
  Before: Integer;
begin
  OpenThings;
  Form.Preferences.Put(PrefHintDelay, '0');
  NewLineAfter('AThing.SetLongName(''');
  TypeText('whi');
  Form.Poll;
  AssertTrue('the list has just opened', ListShown);
  Before := Editor.Strings.Count;
  Press(VK_RETURN);
  AssertEquals('Enter was meant for the text', Before + 1,
    Editor.Strings.Count);
end;

procedure TMainFormCodeHintsTests.ASignAcceptsAfterTheUserMovedInTheList;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('ath');
  WaitForList('AThing');
  Press(VK_DOWN);
  Press(VK_UP);
  TypeText('.');
  AssertEquals('  AThing.', Line(Editor.Carets[0].PosY));
end;

procedure TMainFormCodeHintsTests.ASignAloneAcceptsNothing;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('ath');
  WaitForList('AThing');
  TypeText('.');
  AssertEquals('  ath.', Line(Editor.Carets[0].PosY));
end;

procedure TMainFormCodeHintsTests.EscapeKeepsTheListClosedForThatWord;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('ath');
  WaitForList('AThing');
  Press(VK_ESCAPE);
  AssertFalse(ListShown);
  TypeText('i');
  Wait(400);
  AssertFalse('the user said no', ListShown);
  TypeText('; ath');
  WaitForList('AThing');
end;

procedure TMainFormCodeHintsTests.ASnippetIsExpanded;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('tryf');
  Press(VK_SPACE, [ssCtrl]);
  WaitForList('tryf');
  AssertEquals('tryf', Form.Hints.List.Titles[0]);
  Press(VK_TAB);
  AssertTrue('the lines of it: ' + UTF8Encode(Editor.Strings.TextString_Unicode),
    LineOfText('finally') > 0);
end;

procedure TMainFormCodeHintsTests.TabStillExpandsAWholeTrigger;
var
  Pressed: Word;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('for');
  Wait(300);
  Pressed := VK_TAB;
  Form.OnKeyDown(Form, Pressed, []);
  AssertEquals('the list leaves the key to the editor', VK_TAB, Pressed);
  Editor.OnKeyDown(Editor, Pressed, []);
  AssertTrue('and the loop is there', LineOfText('for i := 0 to n do') > 0);
end;

procedure TMainFormCodeHintsTests.ParametersFollowTheCaret;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('AThing.SetLongName(');
  WaitForCall;
  TypeText('''a, b''');
  AssertTrue('a comma in a string does not count', Pos(
    '<b>const AName: string</b>', Form.Hints.Call.HeadLabel.Html) > 0);
  TypeText(', ');
  AssertTrue('the second one: ' + Form.Hints.Call.HeadLabel.Html,
    Pos('<b>ACount: Integer</b>', Form.Hints.Call.HeadLabel.Html) > 0);
  Editor.DoCaretSingle(22, Editor.Carets[0].PosY);
  Editor.OnChangeCaretPos(Editor);
  AssertTrue('and back', Pos('<b>const AName: string</b>',
    Form.Hints.Call.HeadLabel.Html) > 0);
  Editor.DoCaretSingle(4, Editor.Carets[0].PosY);
  Editor.OnChangeCaretPos(Editor);
  AssertFalse('outside of the brackets there is nothing to show',
    CallShown);
end;

procedure TMainFormCodeHintsTests.OverloadsAreGoneThroughWithTheArrows;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('Join(');
  WaitForCall;
  AssertEquals('1 of 2:  Join(A, B: Integer): Integer',
    Form.Hints.Call.Head);
  Press(VK_DOWN);
  AssertEquals('2 of 2:  Join(const A: string): string',
    Form.Hints.Call.Head);
  Press(VK_DOWN);
  AssertEquals('1 of 2:  Join(A, B: Integer): Integer',
    Form.Hints.Call.Head);
  Press(VK_DOWN);
  TypeText('1,');
  AssertEquals('the one that takes two is shown', '1 of 2:  Join(A, B: ' +
    'Integer): Integer', Form.Hints.Call.Head);
  Press(VK_ESCAPE);
  AssertFalse(CallShown);
end;

procedure TMainFormCodeHintsTests.QuickInfoShowsDeclarationAndComment;
begin
  OpenThings;
  CaretAfter('AThing.SetLo');
  Form.Commands.Run('workbench.quickinfo');
  WaitForInfo;
  AssertEquals('public procedure TThing.SetLongName(const AName: string; ' +
    'ACount: Integer);', Form.Hints.Info.Head);
  AssertEquals('Gives the thing its name.',
    Form.Hints.Info.NoteLabel.Caption);
  AssertEquals('things.pas, line 11', Form.Hints.Info.PlaceLabel.Caption);
  Press(VK_LEFT);
  AssertFalse('the next key takes it away', InfoShown);
end;

procedure TMainFormCodeHintsTests.QuickInfoComesWhenTheMouseRests;
var
  Index: Integer;
  Place: TPoint;
begin
  Form.Show;
  OpenThings;
  Application.ProcessMessages;
  Index := LineOfText('FName := AName');
  with Editor.CaretPosToClientPos(Classes.Point(4, Index)) do
    Place := Classes.Point(X + 2, Y + 4);
  Editor.OnMouseMove(Editor, [], Place.X, Place.Y);
  Wait(100);
  AssertFalse('not at once', InfoShown);
  WaitForInfo;
  AssertEquals('private var TThing.FName: string', Form.Hints.Info.Head);
  Editor.OnMouseMove(Editor, [], Place.X + 3, Place.Y);
  AssertTrue('it stays while the mouse is on the word', InfoShown);
  Editor.OnMouseMove(Editor, [], Place.X, Place.Y + 200);
  AssertFalse('and goes with it', InfoShown);
end;

procedure TMainFormCodeHintsTests.ASyntaxErrorIsUnderlinedAndExplained;
var
  Deadline: QWord;
begin
  OpenThings;
  Form.Preferences.Put(PrefHintSyntaxDelay, '200');
  CaretAfter('  TThing = class');
  TypeText(' (');
  Deadline := GetTickCount64 + AnswerWithinMs;
  while (Form.Hints.Trouble = '') and (GetTickCount64 < Deadline) do
    Wait(20);
  AssertTrue('there is an error', Form.Hints.Trouble <> '');
  AssertEquals('underlined', 1, Editor.Attribs.Count);
end;

procedure TMainFormCodeHintsTests.ACorrectedErrorIsGone;
begin
  ASyntaxErrorIsUnderlinedAndExplained;
  Editor.DoCommand(cCommand_KeyBackspace, TATCommandInvoke.Internal);
  Form.Poll;
  AssertEquals('at the first change', 0, Editor.Attribs.Count);
  Wait(1500);
  AssertEquals('and for good', '', Form.Hints.Trouble);
end;

procedure TMainFormCodeHintsTests.CompleteCodeIsOneUndoStep;
var
  Before: string;
  Deadline: QWord;
begin
  OpenThings;
  NewLineAfter('property Name: string read FName;');
  TypeText('procedure Fresh;');
  Before := UTF8Encode(Editor.Strings.TextString_Unicode);
  Press(VK_C, [ssCtrl, ssShift]);
  Deadline := GetTickCount64 + AnswerWithinMs;
  while (LineOfText('procedure TThing.Fresh;') < 0) and
    (GetTickCount64 < Deadline) do
    Wait(20);
  AssertTrue('the body is there',
    LineOfText('procedure TThing.Fresh;') > 0);
  AssertTrue('and the caret in it: ' + IntToStr(Editor.Carets[0].PosY),
    Abs(Editor.Carets[0].PosY - LineOfText('procedure TThing.Fresh;')) < 4);
  Editor.DoCommand(cCommand_Undo, TATCommandInvoke.MenuMain);
  AssertEquals('one undo takes it back', Before,
    UTF8Encode(Editor.Strings.TextString_Unicode));
end;

procedure TMainFormCodeHintsTests.DeclarationOrBodyGoesBothWays;
var
  Deadline: QWord;
  Declared: Integer;
begin
  OpenThings;
  Declared := 10;
  Editor.DoCaretSingle(16, Declared);
  Press(VK_UP, [ssCtrl, ssShift]);
  Deadline := GetTickCount64 + AnswerWithinMs;
  while (Editor.Carets[0].PosY = Declared) and
    (GetTickCount64 < Deadline) do
    Wait(20);
  AssertTrue('in its body', Editor.Carets[0].PosY >
    LineOfText('procedure TThing.SetLongName') - 1);
  Press(VK_UP, [ssCtrl, ssShift]);
  Deadline := GetTickCount64 + AnswerWithinMs;
  while (Editor.Carets[0].PosY <> Declared) and
    (GetTickCount64 < Deadline) do
    Wait(20);
  AssertEquals('and back', Declared, Editor.Carets[0].PosY);
end;

procedure TMainFormCodeHintsTests.
  WithoutAProjectTheWordsOfTheFileAreOffered;
begin
  WriteTestFile(Root + 'notes.txt', 'Something remarkable'#10#10);
  AssertTrue(Form.OpenDocument(Root + 'notes.txt'));
  Form.Poll;
  Form.ActiveControl := Editor;
  Editor.DoCaretSingle(0, 1);
  TypeText('rem');
  WaitForList('remarkable');
  AssertTrue('keywords of Pascal have no place here', Pos('repeat',
    string.Join(' ', Form.Hints.List.Titles)) = 0);
end;

procedure TMainFormCodeHintsTests.NonAsciiTextBeforeTheCaretDoesNotShiftIt;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  Editor.TextInsertAtCarets(UTF8Decode('{ '#$E5#$90#$8D#$E5#$AD#$97' } '),
    False, False, False);
  TypeText('AThing.sln');
  WaitForList('SetLongName');
  Press(VK_TAB);
  AssertEquals('{ '#$E5#$90#$8D#$E5#$AD#$97' } AThing.SetLongName()',
    Trim(Line(Editor.Carets[0].PosY)));
  WaitForCall;
end;

procedure TMainFormCodeHintsTests.AnotherTabClosesEverything;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('ath');
  WaitForList('AThing');
  AssertTrue(Form.OpenDocument(Root + 'demo.lpr'));
  Form.Poll;
  AssertFalse(ListShown);
end;

procedure TMainFormCodeHintsTests.AssertOnTop(AHint: TWinControl);
var
  Middle: TPoint;
begin
  AssertTrue(AHint.Name + ' is shown', AHint.Visible);
  Middle := Classes.Point(AHint.Left + AHint.Width div 2,
    AHint.Top + AHint.Height div 2);
  AssertTrue(AHint.Name + ' stands in front of the editor',
    ChildWindowFromPointEx(AHint.Parent.Handle, Middle,
    CWP_SKIPINVISIBLE) = AHint.Handle);
end;

procedure TMainFormCodeHintsTests.HintsLookRight;
begin
  Form.Show;
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('s');
  WaitForList('string');
  Wait(300);
  AssertOnTop(Form.Hints.List);
  KeepPictureOf(Form, 'hints-list', [Form.Hints.List]);
  TypeText('etlength(x');
  WaitForCall;
  AssertOnTop(Form.Hints.Call);
  KeepPictureOf(Form, 'hints-call', [Form.Hints.Call, Form.Hints.List]);
  CaretAfter('AThing.SetLo');
  Form.Commands.Run('workbench.quickinfo');
  WaitForInfo;
  AssertOnTop(Form.Hints.Info);
  KeepPictureOf(Form, 'hints-info', [Form.Hints.Info]);
end;

procedure TMainFormCodeHintsTests.TheChosenRowStaysWhenTheWorkerAnswers;
var
  Chosen: TTyChoice;
  Wanted: string;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('e');
  Press(VK_SPACE, [ssCtrl]);
  AssertTrue('the keywords are there at once', ListShown);
  Press(VK_DOWN);
  Press(VK_DOWN);
  AssertTrue(Form.Hints.List.TryChosen(Chosen));
  Wanted := Chosen.Text;
  WaitForList('EnumResTypeProc');
  AssertTrue(Form.Hints.List.TryChosen(Chosen));
  AssertEquals('what the user chose stays chosen', Wanted, Chosen.Text);
  Press(VK_RETURN);
  AssertEquals('  ' + Wanted, Line(Editor.Carets[0].PosY));
end;

procedure TMainFormCodeHintsTests.ACutAnswerIsAskedAgainWhenMoreWasTyped;
var
  Response: TTyLangResponse;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('s');
  Press(VK_SPACE, [ssCtrl]);
  TypeText('etlengt');
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('SetLengthOfNothing', '', '', 0, 0, 0);
  Response.Truncated := True;
  Form.Controller.HandleLanguageResponse(nil, lrkCompletion, Response);
  WaitForList('SetLength');
end;

procedure TMainFormCodeHintsTests.HintsFollowTheTextThatScrolls;
var
  Before: Integer;
begin
  OpenThings;
  Form.Height := 480;
  Form.Show;
  NewLineAfter('AThing.SetLongName(''');
  Editor.LineTop := Editor.Carets[0].PosY - 6;
  Editor.Update;
  TypeText('setlength(');
  WaitForCall;
  Before := Form.Hints.Call.Top;
  AssertTrue('there is something to scroll', Editor.LineTop > 4);
  Editor.LineTop := Editor.LineTop + 2;
  Editor.Update;
  Wait(100);
  AssertTrue('the parameters move with their line',
    CallShown and (Form.Hints.Call.Top < Before));
  Editor.LineTop := 0;
  Editor.Update;
  Wait(100);
  AssertFalse('and go when it is out of sight', CallShown);
end;

procedure TMainFormCodeHintsTests.AKeywordInCapitalsIsComplete;
var
  Before: Integer;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('BEGIN');
  Press(VK_SPACE, [ssCtrl]);
  Wait(300);
  Before := Editor.Strings.Count;
  Press(VK_RETURN);
  AssertEquals('a new line', Before + 1, Editor.Strings.Count);
  AssertEquals('the word as it was typed', 'BEGIN',
    Trim(Line(Editor.Carets[0].PosY - 1)));
end;

procedure TMainFormCodeHintsTests.EveryCaretGetsTheName;
var
  First: Integer;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  First := Editor.Carets[0].PosY;
  TypeText('ath');
  Editor.DoCommand(cCommand_KeyEnter, TATCommandInvoke.Internal);
  TypeText('ath');
  Editor.Carets.Add(5, First);
  Press(VK_SPACE, [ssCtrl]);
  WaitForList('AThing');
  Press(VK_TAB);
  AssertEquals('  AThing', Line(First));
  AssertEquals('  AThing', Line(First + 1));
  AssertEquals('they stay', 2, Editor.Carets.Count);
  Editor.DoCommand(cCommand_Undo, TATCommandInvoke.MenuMain);
  AssertEquals('one step', '  ath', Line(First));
end;

procedure TMainFormCodeHintsTests.SuggestSaysWhyThereIsNothing;
var
  Deadline: QWord;
begin
  OpenThings;
  CaretAfter('  TThing = class');
  Editor.TextInsertAtCarets(' ) ', False, False, False);
  CaretAfter('AThing.');
  Form.ClearOutputForTest;
  Press(VK_SPACE, [ssCtrl]);
  Deadline := GetTickCount64 + AnswerWithinMs;
  while (Pos('expected', Form.OutputTextForTest) = 0) and
    (GetTickCount64 < Deadline) do
    Wait(20);
  AssertTrue('the trouble is told: ' + Form.OutputTextForTest,
    Pos('expected', Form.OutputTextForTest) > 0);
end;

procedure TMainFormCodeHintsTests.AKeyIsNotKeptWaitingByTheList;
var
  Before: Integer;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('s');
  Press(VK_SPACE, [ssCtrl]);
  WaitForList('SetLength');
  Before := Length(Form.Hints.List.Titles);
  TypeText('etlen');
  AssertEquals('the list follows after the key', Before,
    Length(Form.Hints.List.Titles));
  Press(VK_TAB);
  AssertEquals('but what is accepted fits what was typed',
    '  SetLength()', Line(Editor.Carets[0].PosY));
  NewLineAfter('SetLength(');
  TypeText('s');
  Press(VK_SPACE, [ssCtrl]);
  WaitForList('SetLength');
  TypeText('etlen');
  Form.Poll;
  AssertTrue('at the next tick it is narrower',
    Length(Form.Hints.List.Titles) < Before);
end;

procedure TMainFormCodeHintsTests.WithoutAnswersTheWordsOfTheTextAreOffered;
var
  Deadline: QWord;
begin
  OpenThings;
  NewLineAfter('AThing.SetLongName(''');
  TypeText('fna');
  Press(VK_SPACE, [ssCtrl]);
  Deadline := GetTickCount64 + 3000;
  while (GetTickCount64 < Deadline) and not ListShown do
  begin
    Form.Controller.ForgetAnswer(lrkCompletion);
    Form.Poll;
    Sleep(10);
  end;
  AssertTrue('a worker that never answers is given up', ListShown);
  AssertEquals('FName', Form.Hints.List.Titles[0]);
end;

initialization
  RegisterTest(TMainFormCodeHintsTests);

end.
