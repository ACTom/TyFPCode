unit test_mainform_debugcontrol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyControls.Edit,
  tyfpcode.ui.valuesframe, test_mainform_values;

type
  TMainFormNextStatementTests = class(TMainFormDebugCase)
  private
    FWaiter: Int64;
    FTopLine: Integer;
    FWantedLine: Integer;
    function KnowsWaiter: Boolean;
    function HasPlaces: Boolean;
    function IsRefused: Boolean;
    function StandsThere: Boolean;
    function HasScrolled: Boolean;
    function BandX: Integer;
    function MiddleOf(ALine: Integer): Integer;
    function Moved: Integer;
    procedure Mouse(AMessage: Cardinal; AKeys: PtrInt; X, Y: Integer);
    procedure Press(ALine: Integer);
    procedure DragTo(ALine: Integer);
    procedure Drop(ALine: Integer);
    procedure StopInMoves;
    procedure WaitForThe(ALine: Integer);
    procedure StaysAt(ALine: Integer);
  published
    procedure TheArrowIsDraggedToAnotherLine;
    procedure ItGoesBackToo;
    procedure ItOnlyGoesWhereItsRoutineHasCode;
    procedure DroppedOnItsOwnLineItStays;
    procedure DroppedBelowTheTextItStays;
    procedure HeldBelowTheEdgeTheTextScrolls;
    procedure EscapeLeavesItWhereItIs;
    procedure TheRightButtonLeavesItWhereItIs;
    procedure AClickOnItStillSetsABreakpoint;
    procedure ADragEndsWhenTheProgramGoesOn;
    procedure TheTextIsNotTouchedByADrag;
    procedure TheCommandMovesToTheCaret;
    procedure TheGutterMenuMovesToItsLine;
    procedure TheEditorMenuMovesToTheClickedLine;
    procedure ARefusalIsTold;
    procedure AnotherThreadMovesInItsOwnCode;
    procedure AChangedSourceIsRefused;
    procedure ALineInsideAStatementIsRefused;
    procedure ALineOfAnotherFileIsRefusedAloud;
    procedure TheGutterBelowTheTextIsNoLine;
    procedure AMoveWithoutTheButtonLetsItGo;
  end;

  TMainFormChangeTests = class(TMainFormDebugCase)
  private
    function CellEdit(AView: TTyValuesFrame): TTyEdit;
    function HasMessage: Boolean;
    function HasNoText: Boolean;
    function IsCutThere: Boolean;
    function KnowsThreads: Boolean;
    function OutputHas(const AText: string): Integer;
    procedure ChooseValue(AView: TTyValuesFrame; const APath: string);
    procedure BringInSight(const APath: string);
    procedure StopInTexts;
    procedure TypeValue(AView: TTyValuesFrame; const APath, AText: string);
    procedure WaitForCut(const AStart: string);
    procedure WaitForText;
  published
    procedure ATextIsChangedInLocals;
    procedure APropertyIsChangedThroughItsFunction;
    procedure AWatchIsChanged;
    procedure TheEvaluateDialogChangesToo;
    procedure QuotesInATextStay;
    procedure ACutTextOpensWhole;
    procedure ALongTextKeepsItsLines;
    procedure ATextLeftAsItIsIsNotWritten;
    procedure AValueThatCannotBeChangedOnlyShows;
    procedure ARefusedValueIsToldAndStays;
    procedure OtherLinesAreReadAgain;
    procedure AVariableOfAnotherThreadIsChanged;
    procedure ATextOfAnotherFrameIsOnlyShown;
  end;

  TMainFormRestartTests = class(TMainFormDebugCase)
  private
    FSessions: Integer;
    function HasFailed: Boolean;
    function HasRestarted: Boolean;
    function HasRunOut: Boolean;
    function IsOver: Boolean;
    function Starts: Integer;
    procedure WaitForTheRestart;
    procedure StartAtTwo;
    procedure Wait(AMs: Integer);
  published
    procedure ItBeginsAnewAtTheSameBreakpoints;
    procedure ARunningProgramIsRestarted;
    procedure AChangedSourceIsBuiltFirst;
    procedure NothingStartsWhenTheBuildFails;
    procedure StoppingAfterwardsWins;
    procedure WithoutASessionThereIsNothingToRestart;
    procedure ItWaitsForABuildThatRuns;
    procedure AStartByHandForgetsIt;
  end;

implementation

uses
  Windows, Controls, Forms, LCLType, Menus, ATSynEdit, tyfpcode.app.controller,
  tyfpcode.build.outputchannels, tyfpcode.debug.callstack,
  tyfpcode.debug.client,
  tyfpcode.debug.payload, tyfpcode.debug.valuetree, tyfpcode.mainform;

const
  ShortProgram = 'program threads;'#10#10'begin'#10'  WriteLn(''one'');'#10 +
    '  WriteLn(''two'');'#10'end.';

procedure TMainFormNextStatementTests.StopInMoves;
begin
  OpenProgram('threads.lpr', 'people.pas');
  StopAt('WriteLn(''two'')');
  Editor.LineTop := LineOf('WriteLn(''two'')') - 15;
  Editor.Update;
end;

function TMainFormNextStatementTests.HasPlaces: Boolean;
begin
  Result := not Form.Controller.MayMoveNextTo(1);
end;

function TMainFormNextStatementTests.KnowsWaiter: Boolean;
var
  Line: TTyStackLine;
begin
  FWaiter := 0;
  for Line in Form.Controller.CallStack.Lines do
    if Line.Name = 'Waiter' then
      FWaiter := Line.Thread;
  Result := FWaiter <> 0;
end;

function TMainFormNextStatementTests.IsRefused: Boolean;
var
  Index: Integer;
begin
  Result := False;
  for Index := 0 to Form.ToastCardCount - 1 do
    Result := Result or (Form.ToastCards[Index].Title = DebugMoveRefused);
end;

function TMainFormNextStatementTests.StandsThere: Boolean;
begin
  Result := HasStopped and (Form.Controller.DebugStop.Line = FWantedLine);
end;

procedure TMainFormNextStatementTests.WaitForThe(ALine: Integer);
begin
  FWantedLine := ALine;
  try
    PollFor(Format('standing at line %d', [ALine]), @StandsThere);
  except
    on E: EAssertionFailedError do
      Fail(Format('%s, it is at %d, refused: %s', [E.Message,
        Form.Controller.DebugStop.Line, BoolToStr(IsRefused, True)]));
  end;
  Form.Poll;
end;

procedure TMainFormNextStatementTests.StaysAt(ALine: Integer);
var
  Until_: QWord;
begin
  Until_ := GetTickCount64 + 250;
  repeat
    Form.Poll;
    Sleep(5);
  until GetTickCount64 > Until_;
  AssertTrue('it still stands', HasStopped);
  AssertEquals(ALine, Form.Controller.DebugStop.Line);
  AssertEquals('it did not move at all', Ord(dsrCursor),
    Ord(Form.Controller.DebugStop.Reason));
  AssertFalse('nothing was asked for that is refused', IsRefused);
end;

function TMainFormNextStatementTests.BandX: Integer;
begin
  Result := Editor.RectGutter.Left + 6;
end;

function TMainFormNextStatementTests.MiddleOf(ALine: Integer): Integer;
begin
  Result := Editor.CaretPosToClientPos(Classes.Point(0, ALine - 1)).Y +
    Editor.TextCharSize.Y div 2;
end;

function TMainFormNextStatementTests.Moved: Integer;
begin
  Result := Form.EditorDesk.TargetLine;
end;

procedure TMainFormNextStatementTests.Mouse(AMessage: Cardinal;
  AKeys: PtrInt; X, Y: Integer);
begin
  SendMessage(Editor.Handle, AMessage, WPARAM(AKeys),
    LPARAM((Y shl 16) or (X and $FFFF)));
end;

procedure TMainFormNextStatementTests.Press(ALine: Integer);
begin
  Mouse(WM_LBUTTONDOWN, MK_LBUTTON, BandX, MiddleOf(ALine));
  if Form.DebugDesk.Arrow.IsDragging then
    PollFor('knowing the lines', @HasPlaces);
end;

procedure TMainFormNextStatementTests.DragTo(ALine: Integer);
begin
  Mouse(WM_MOUSEMOVE, MK_LBUTTON, BandX + 2, MiddleOf(ALine));
end;

procedure TMainFormNextStatementTests.Drop(ALine: Integer);
begin
  Mouse(WM_LBUTTONUP, 0, BandX + 2, MiddleOf(ALine));
end;

procedure TMainFormNextStatementTests.TheArrowIsDraggedToAnotherLine;
var
  Goal, Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Goal := LineOf('WriteLn(''four'')');
  Press(Start);
  AssertTrue('the arrow is held', Form.DebugDesk.Arrow.IsDragging);
  DragTo(Start + 1);
  AssertEquals(Start + 1, Moved);
  DragTo(Goal);
  AssertEquals('the line it would go to is marked', Goal, Moved);
  AssertEquals(crHandPoint, Editor.Cursor);
  Form.Poll;
  KeepPictureOf(Form, 'debug-arrow');
  Drop(Goal);
  AssertFalse(Form.DebugDesk.Arrow.IsDragging);
  AssertEquals('the mark is gone', 0, Moved);
  WaitForThe(Goal);
  AssertEquals(Ord(dsrMoved), Ord(Form.Controller.DebugStop.Reason));
  AssertEquals('no breakpoint was set', 0, Length(
    Form.Controller.BreakpointLines(Form.Controller.Document.Path)));
end;

procedure TMainFormNextStatementTests.ItGoesBackToo;
var
  Goal, Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Goal := LineOf('WriteLn(''one'')');
  Press(Start);
  DragTo(Goal);
  Drop(Goal);
  WaitForThe(Goal);
  Run('workbench.debug.stepover');
  WaitForThe(Start);
end;

procedure TMainFormNextStatementTests.ItOnlyGoesWhereItsRoutineHasCode;
var
  Goal, Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Goal := LineOf('after the brief one');
  Press(Start);
  DragTo(LineOf('WriteLn(''loop ''') + 1);
  AssertEquals('an empty line', 0, Moved);
  AssertEquals(crNoDrop, Editor.Cursor);
  DragTo(Goal);
  AssertEquals('another routine', 0, Moved);
  DragTo(LineOf('WriteLn(''caught '''));
  AssertEquals('an except block', 0, Moved);
  DragTo(Goal);
  AssertEquals(crNoDrop, Editor.Cursor);
  Drop(Goal);
  AssertEquals('the pointer is as before', crDefault, Editor.Cursor);
  StaysAt(Start);
end;

procedure TMainFormNextStatementTests.DroppedOnItsOwnLineItStays;
var
  Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Press(Start);
  DragTo(Start + 1);
  DragTo(Start);
  AssertEquals(0, Moved);
  Drop(Start);
  StaysAt(Start);
  AssertEquals('it was no click', 0, Length(
    Form.Controller.BreakpointLines(Form.Controller.Document.Path)));
end;

procedure TMainFormNextStatementTests.DroppedBelowTheTextItStays;
var
  Bottom, Start: Integer;
begin
  OpenSource('threads.lpr', 'people.pas', ShortProgram);
  StopAt('WriteLn(''one'')');
  Start := Form.Controller.DebugStop.Line;
  Press(Start);
  AssertTrue(Form.DebugDesk.Arrow.IsDragging);
  Bottom := MiddleOf(LineOf('end.')) + 3 * Editor.TextCharSize.Y;
  AssertTrue('there is room below the text', Bottom < Editor.ClientHeight);
  Mouse(WM_MOUSEMOVE, MK_LBUTTON, BandX, Bottom);
  AssertEquals(0, Moved);
  Mouse(WM_LBUTTONUP, 0, BandX, Bottom);
  StaysAt(Start);
end;

function TMainFormNextStatementTests.HasScrolled: Boolean;
begin
  Result := Editor.LineTop > FTopLine + 2;
end;

procedure TMainFormNextStatementTests.HeldBelowTheEdgeTheTextScrolls;
var
  Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Editor.LineTop := Start - 10;
  Editor.Update;
  Press(Start);
  FTopLine := Editor.LineTop;
  Mouse(WM_MOUSEMOVE, MK_LBUTTON, BandX, Editor.ClientHeight + 5);
  AssertEquals('there is no line there', 0, Moved);
  PollFor('scrolling', @HasScrolled);
  DragTo(LineOf('WriteLn(''four'')'));
  AssertEquals(LineOf('WriteLn(''four'')'), Moved);
  FTopLine := Editor.LineTop;
  Form.Poll;
  Sleep(150);
  Application.ProcessMessages;
  AssertEquals('inside it rests', FTopLine, Editor.LineTop);
  SendMessage(Editor.Handle, WM_KEYDOWN, VK_ESCAPE, 0);
end;

procedure TMainFormNextStatementTests.EscapeLeavesItWhereItIs;
var
  Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Press(Start);
  DragTo(Start + 1);
  SendMessage(Editor.Handle, WM_KEYDOWN, VK_ESCAPE, 0);
  AssertFalse(Form.DebugDesk.Arrow.IsDragging);
  AssertEquals(0, Moved);
  AssertTrue('the mouse is free', GetCaptureControl <> Editor);
  Drop(Start + 1);
  StaysAt(Start);
end;

procedure TMainFormNextStatementTests.TheRightButtonLeavesItWhereItIs;
var
  Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Press(Start);
  DragTo(Start + 1);
  Mouse(WM_RBUTTONDOWN, MK_LBUTTON or MK_RBUTTON, BandX,
    MiddleOf(Start + 1));
  AssertFalse(Form.DebugDesk.Arrow.IsDragging);
  Drop(Start + 1);
  StaysAt(Start);
end;

procedure TMainFormNextStatementTests.AClickOnItStillSetsABreakpoint;
var
  Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Press(Start);
  Drop(Start);
  AssertEquals(1, Length(Form.Controller.BreakpointLines(
    Form.Controller.Document.Path)));
  AssertEquals(Start, Form.Controller.BreakpointLines(
    Form.Controller.Document.Path)[0]);
  Press(Start);
  Drop(Start);
  AssertEquals('and takes it away', 0, Length(
    Form.Controller.BreakpointLines(Form.Controller.Document.Path)));
end;

procedure TMainFormNextStatementTests.ADragEndsWhenTheProgramGoesOn;
var
  Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Press(Start);
  DragTo(Start + 1);
  Form.Controller.DebugContinue;
  WaitForThe(LineOf('raise Exception'));
  AssertFalse('the old arrow is let go', Form.DebugDesk.Arrow.IsDragging);
  AssertEquals(0, Moved);
  Drop(Start + 1);
  Form.Poll;
  Form.Poll;
  AssertEquals(LineOf('raise Exception'), Form.Controller.DebugStop.Line);
end;

procedure TMainFormNextStatementTests.TheTextIsNotTouchedByADrag;
var
  Start: Integer;
  Text: string;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Text := EditorText;
  Press(Start);
  DragTo(Start + 1);
  DragTo(Start + 6);
  Drop(Start + 6);
  AssertEquals('one caret', 1, Editor.Carets.Count);
  AssertEquals('nothing is selected', '', string(Editor.TextSelected));
  AssertEquals(Text, EditorText);
end;

procedure TMainFormNextStatementTests.TheCommandMovesToTheCaret;
var
  Goal: Integer;
begin
  OpenProgram('threads.lpr', 'people.pas');
  AssertFalse('nothing is stopped', Command(
    'workbench.debug.setnext').Enabled);
  StopAt('WriteLn(''two'')');
  Goal := LineOf('WriteLn(''in try'')');
  Put(Goal);
  inherited Press(VK_F10, [ssCtrl, ssShift]);
  AssertTrue('the key is taken', Taken);
  WaitForThe(Goal);
end;

procedure TMainFormNextStatementTests.TheGutterMenuMovesToItsLine;
var
  Goal: Integer;
begin
  StopInMoves;
  Goal := LineOf('WriteLn(''three'')');
  Form.DebugDesk.SetGutterLine(Goal);
  Form.DebugFrame.GutterMenu.OnPopup(nil);
  AssertTrue(Form.DebugFrame.GutterNextItem.Enabled);
  Form.DebugFrame.GutterNextItem.Click;
  WaitForThe(Goal);
  Form.Controller.StopDebugging;
  PollFor('the end', @HasEnded);
  Form.DebugFrame.GutterMenu.OnPopup(nil);
  AssertFalse(Form.DebugFrame.GutterNextItem.Enabled);
end;

procedure TMainFormNextStatementTests.TheEditorMenuMovesToTheClickedLine;
var
  Goal: Integer;
  Menu: TPopupMenu;

  function Offered: TMenuItem;
  begin
    Menu.OnPopup(Menu);
    for Result in Menu.Items do
      if Result.Caption = 'Set Next Statement' then
        Exit;
    Fail('it is not in the menu');
  end;

begin
  OpenProgram('threads.lpr', 'people.pas');
  Menu := Editor.PopupText;
  AssertFalse('nothing is stopped', Offered.Enabled);
  StopAt('WriteLn(''two'')');
  Goal := LineOf('WriteLn(''three'')');
  Editor.LineTop := Goal - 15;
  Editor.Update;
  Mouse(WM_RBUTTONDOWN, MK_RBUTTON, Editor.RectMain.Left + 40,
    MiddleOf(Goal));
  AssertEquals('the caret goes to the click', Goal,
    Editor.Carets[0].PosY + 1);
  AssertTrue(Offered.Enabled);
  Offered.Click;
  WaitForThe(Goal);
end;

procedure TMainFormNextStatementTests.ARefusalIsTold;
var
  Start: Integer;
begin
  StopInMoves;
  Start := Form.Controller.DebugStop.Line;
  Put(LineOf('after the brief one'));
  Run('workbench.debug.setnext');
  PollFor('the refusal', @IsRefused);
  AssertTrue('it still stands', HasStopped);
  AssertEquals(Start, Form.Controller.DebugStop.Line);
end;

procedure TMainFormNextStatementTests.AnotherThreadMovesInItsOwnCode;
begin
  StopInMoves;
  PollFor('the threads', @KnowsWaiter);
  Form.Controller.SelectDebugThread(FWaiter);
  Form.Poll;
  Put(LineOf('Inc(Turns)'));
  Run('workbench.debug.setnext');
  PollFor('the refusal', @IsRefused);
  AssertEquals('the stopped one stays', LineOf('WriteLn(''two'')'),
    Form.Controller.DebugStop.Line);
end;

procedure TMainFormChangeTests.StopInTexts;
begin
  OpenProgram('threads.lpr', 'people.pas');
  AssertTrue(Form.OpenDocument(Root + 'people.pas'));
  Form.Poll;
  StopAt('WriteLn(''texts'')');
  FView := Form.DebugFrame.Locals;
end;

procedure TMainFormChangeTests.BringInSight(const APath: string);
begin
  FView.Render;
  FView.SelectId(NodeAt(FView, APath));
  FView.ValuesTree.ScrollIntoView(FView.ValuesTree.FocusedNode);
end;

function TMainFormChangeTests.CellEdit(AView: TTyValuesFrame): TTyEdit;
var
  Index: Integer;
begin
  for Index := 0 to AView.ValuesTree.ControlCount - 1 do
    if AView.ValuesTree.Controls[Index] is TTyEdit then
      Exit(TTyEdit(AView.ValuesTree.Controls[Index]));
  Result := nil;
end;

function TMainFormChangeTests.HasMessage: Boolean;
begin
  Result := Dialogs.Messages.Count > 0;
end;

function TMainFormChangeTests.HasNoText: Boolean;
begin
  Result := not TextWindowIsOpen;
end;

procedure TMainFormChangeTests.ChooseValue(AView: TTyValuesFrame;
  const APath: string);
begin
  AView.Render;
  AssertTrue(APath + ' is there', NodeAt(AView, APath) >= 0);
  AView.SelectId(NodeAt(AView, APath));
  AView.ValuesTree.SetFocus;
  SendMessage(AView.ValuesTree.Handle, WM_KEYDOWN, VK_F2, 0);
end;

procedure TMainFormChangeTests.TypeValue(AView: TTyValuesFrame;
  const APath, AText: string);
begin
  ChooseValue(AView, APath);
  AssertTrue(APath + ' is edited', AView.ValuesTree.IsEditing);
  CellEdit(AView).Text := AText;
  AView.ValuesTree.EndEditNode;
end;

function TMainFormChangeTests.IsCutThere: Boolean;
var
  Shown: string;
begin
  Shown := TextOf('First', ValueColumn);
  Result := (Pos(FWantedText, Shown) = 1) and
    (Copy(Shown, Length(Shown) - 2, 3) = '...');
end;

procedure TMainFormChangeTests.WaitForCut(const AStart: string);
begin
  FWantedText := AStart;
  PollFor('the start of the text', @IsCutThere);
end;

procedure TMainFormChangeTests.WaitForText;
begin
  PollFor('the window of the text', @TextWindowIsOpen);
end;

procedure TMainFormChangeTests.ATextIsChangedInLocals;
begin
  StopInTexts;
  TypeValue(FView, 'First', 'eins');
  WaitFor(FView, 'First', '''eins''');
  AssertEquals('who shared it keeps it', '''first 0''',
    TextOf('Second', ValueColumn));
  TypeValue(FView, 'Broad', #$E4#$BD#$A0#$E5#$A5#$BD);
  WaitFor(FView, 'Broad', '''' + #$E4#$BD#$A0#$E5#$A5#$BD + '''');
  TypeValue(FView, 'Short', 'brief');
  WaitFor(FView, 'Short', '''brief''');
end;

procedure TMainFormChangeTests.APropertyIsChangedThroughItsFunction;
begin
  StopInTexts;
  Expand(FView, 'Person');
  Expand(FView, 'Person|Properties');
  WaitFor(FView, 'Person|Properties|Name', '''Ann''');
  TypeValue(FView, 'Person|Properties|Name', 'Berta');
  WaitFor(FView, 'Person|Properties|Name', '''Berta''');
  WaitFor(FView, 'Person|FName', '''Berta''');
end;

procedure TMainFormChangeTests.AWatchIsChanged;
begin
  StopInTexts;
  Form.Controller.AddWatch('Person.Name');
  WaitFor(Form.DebugFrame.Watch, 'Person.Name', '''Ann''');
  TypeValue(Form.DebugFrame.Watch, 'Person.Name', 'Clara');
  WaitFor(Form.DebugFrame.Watch, 'Person.Name', '''Clara''');
end;

procedure TMainFormChangeTests.TheEvaluateDialogChangesToo;
var
  Values: TTyValuesFrame;
begin
  StopInTexts;
  Run('workbench.debug.evaluate');
  Values := Form.DebugDesk.Evaluation.Values;
  Form.DebugDesk.Evaluation.ExpressionCombo.Text := 'Person.Name';
  Form.DebugDesk.Evaluation.EvaluateButton.Click;
  WaitFor(Values, 'Person.Name', '''Ann''');
  TypeValue(Values, 'Person.Name', 'Doris');
  WaitFor(Values, 'Person.Name', '''Doris''');
  Form.DebugDesk.Evaluation.CloseButton.Click;
end;

procedure TMainFormChangeTests.QuotesInATextStay;
begin
  StopInTexts;
  TypeValue(FView, 'First', '''it''''s''#9''so''');
  WaitFor(FView, 'First', '''it''''s''#9''so''');
  ChooseValue(FView, 'First');
  AssertEquals('it is edited as it is shown', '''it''''s''#9''so''',
    CellEdit(FView).Text);
  FView.ValuesTree.CancelEdit;
end;

procedure TMainFormChangeTests.ACutTextOpensWhole;
var
  Whole: string;
begin
  StopInTexts;
  Whole := StringOfChar('a', 150) + '''' + StringOfChar('b', 150);
  TypeValue(FView, 'First', Whole);
  WaitForCut('''aaa');
  ChooseValue(FView, 'First');
  AssertFalse('not in its cell', FView.ValuesTree.IsEditing);
  WaitForText;
  AssertTrue(Form.DebugDesk.TextFrame.ChangeButton.Visible);
  AssertFalse(Form.DebugDesk.TextFrame.WholeText.ReadOnly);
  AssertEquals(Whole, TrimRight(Form.DebugDesk.TextFrame.WholeText.Text));
  Form.DebugDesk.TextFrame.WholeText.Text := 'c' + Whole;
  KeepPictureOf(Form.DebugDesk.TextDialog, 'debug-change-text');
  Form.DebugDesk.TextFrame.ChangeButton.Click;
  PollFor('its end', @HasNoText);
  WaitForCut('''caaa');
  ChooseValue(FView, 'First');
  WaitForText;
  AssertEquals('nothing is lost', 'c' + Whole,
    TrimRight(Form.DebugDesk.TextFrame.WholeText.Text));
  Form.DebugDesk.TextFrame.CloseButton.Click;
end;

procedure TMainFormChangeTests.ALongTextKeepsItsLines;
begin
  StopInTexts;
  TypeValue(FView, 'First', '''one''#10''two''#10');
  WaitFor(FView, 'First', '''one''#10''two''#10');
  OpenMenuAt(FView, 'First');
  FView.ShowTextItem.Click;
  WaitForText;
  AssertEquals('its lines are lines', 0, Pos('''',
    Form.DebugDesk.TextFrame.WholeText.Text));
  Form.DebugDesk.TextFrame.WholeText.Text := StringReplace(
    Form.DebugDesk.TextFrame.WholeText.Text, 'two', 'deux', []);
  Form.DebugDesk.TextFrame.ChangeButton.Click;
  WaitFor(FView, 'First', '''one''#10''deux''#10');
end;

procedure TMainFormChangeTests.ATextLeftAsItIsIsNotWritten;
begin
  StopInTexts;
  Expand(FView, 'Person');
  Expand(FView, 'Person|Properties');
  WaitFor(FView, 'Person|Properties|Name', '''Ann''');
  OpenMenuAt(FView, 'Person|Properties|Name');
  FView.ShowTextItem.Click;
  WaitForText;
  Form.DebugDesk.TextFrame.ChangeButton.Click;
  PollFor('its end', @HasNoText);
  Form.Controller.DebugContinue;
  PollFor('the next stop', @HasStopped);
  AssertEquals('its function was not called', 0, OutputHas('named Ann'));
end;

procedure TMainFormChangeTests.AValueThatCannotBeChangedOnlyShows;
begin
  StopInTexts;
  Expand(FView, 'Person');
  Expand(FView, 'Person|Properties');
  BringInSight('Person|Properties|Loud');
  WaitFor(FView, 'Person|Properties|Loud', '''ANN''');
  ChooseValue(FView, 'Person|Properties|Loud');
  AssertFalse(FView.ValuesTree.IsEditing);
  OpenMenuAt(FView, 'Person|Properties|Loud');
  FView.ShowTextItem.Click;
  WaitForText;
  AssertFalse(Form.DebugDesk.TextFrame.ChangeButton.Visible);
  AssertTrue(Form.DebugDesk.TextFrame.WholeText.ReadOnly);
  Form.DebugDesk.TextFrame.CloseButton.Click;
end;

procedure TMainFormChangeTests.ARefusedValueIsToldAndStays;
begin
  StopInTexts;
  TypeValue(FView, 'Short', 'much too long for it');
  PollFor('the refusal', @HasMessage);
  AssertEquals(1, Dialogs.Messages.Count);
  AssertEquals('''short''', TextOf('Short', ValueColumn));
  Dialogs.Messages.Clear;
  Expand(FView, 'Person');
  Expand(FView, 'Person|Properties');
  WaitFor(FView, 'Person|Properties|Name', '''Ann''');
  TypeValue(FView, 'Person|Properties|Name', '''''');
  PollFor('its exception', @HasMessage);
  AssertTrue(Dialogs.Messages[0], Pos('raised an exception',
    Dialogs.Messages[0]) > 0);
  AssertEquals('''Ann''', TextOf('Person|Properties|Name', ValueColumn));
end;

procedure TMainFormChangeTests.OtherLinesAreReadAgain;
begin
  StopInTexts;
  Form.Controller.AddWatch('Length(First)');
  Form.Controller.AddWatch('Person.Loud');
  Expand(FView, 'Person');
  Expand(FView, 'Person|Properties');
  BringInSight('Person|Properties|Loud');
  WaitFor(FView, 'Person|Properties|Loud', '''ANN''');
  TypeValue(FView, 'Person|Properties|Name', 'Eva');
  WaitFor(FView, 'Person|Properties|Loud', '''EVA''');
  WaitFor(Form.DebugFrame.Watch, 'Person.Loud', '''EVA''');
end;

procedure TMainFormChangeTests.AVariableOfAnotherThreadIsChanged;
var
  Line: TTyStackLine;
  Waiter: Int64;
begin
  OpenProgram('threads.lpr', 'people.pas');
  StopAt('before the brief one');
  Form.Controller.AskDebugThreads;
  PollFor('the threads', @KnowsThreads);
  Waiter := 0;
  for Line in Form.Controller.CallStack.Lines do
    if Line.Name = 'Waiter' then
      Waiter := Line.Thread;
  Form.Controller.SelectDebugThread(Waiter);
  FView := Form.DebugFrame.Locals;
  WaitFor(FView, 'Turns', '41');
  TypeValue(FView, 'Turns', '43');
  WaitFor(FView, 'Turns', '43');
  Expand(FView, 'Person');
  WaitFor(FView, 'Person|FName', '''Wanda''');
  TypeValue(FView, 'Person|FName', 'Wilma');
  WaitFor(FView, 'Person|FName', '''Wilma''');
end;

function TMainFormChangeTests.KnowsThreads: Boolean;
var
  Line: TTyStackLine;
begin
  Result := False;
  for Line in Form.Controller.CallStack.Lines do
    Result := Result or (Line.Name = 'Waiter');
end;

function TMainFormChangeTests.OutputHas(const AText: string): Integer;
var
  Row: Integer;
begin
  Result := 0;
  for Row := 0 to Form.Controller.OutputChannels.View(tocRun).
    RowCount - 1 do
    if Pos(AText, Form.Controller.OutputChannels.View(tocRun).
      RowText(Row)) > 0 then
      Inc(Result);
end;

procedure TMainFormNextStatementTests.AChangedSourceIsRefused;
var
  Index: Integer;
  Told: string;
begin
  StopInMoves;
  Put(2);
  Editor.TextInsertAtCarets('{new}'#10, False, False, False);
  Form.Poll;
  Put(LineOf('WriteLn(''three'')'));
  Run('workbench.debug.setnext');
  PollFor('the refusal', @IsRefused);
  Told := '';
  for Index := 0 to Form.ToastCardCount - 1 do
    Told := Told + Form.ToastCards[Index].Message;
  AssertTrue(Told, Pos('has been changed', Told) > 0);
  AssertEquals('it did not move', Ord(dsrCursor),
    Ord(Form.Controller.DebugStop.Reason));
end;

procedure TMainFormNextStatementTests.ALineInsideAStatementIsRefused;
begin
  OpenSource('threads.lpr', 'people.pas', 'program threads;'#10'begin'#10 +
    '  WriteLn(''one'');'#10'  WriteLn(ParamCount,'#10 +
    '    ParamStr(0));'#10'end.'#10);
  StopAt('WriteLn(''one'')');
  Put(LineOf('ParamStr'));
  Run('workbench.debug.setnext');
  PollFor('the refusal', @IsRefused);
  AssertTrue(Pos('continues a statement', Form.ToastCards[
    Form.ToastCardCount - 1].Message) > 0);
end;

procedure TMainFormNextStatementTests.ALineOfAnotherFileIsRefusedAloud;
var
  Line: Integer;
begin
  StopInMoves;
  Line := Form.Controller.DebugStop.Line;
  AssertTrue(Form.OpenDocument(Root + 'people.pas'));
  Form.Poll;
  Put(Line);
  Run('workbench.debug.setnext');
  PollFor('the refusal', @IsRefused);
end;

procedure TMainFormNextStatementTests.TheGutterBelowTheTextIsNoLine;
var
  Place: TPoint;
begin
  OpenSource('threads.lpr', 'people.pas', ShortProgram);
  StopAt('WriteLn(''one'')');
  Place := Editor.ClientToScreen(Classes.Point(BandX,
    MiddleOf(LineOf('end.')) + 3 * Editor.TextCharSize.Y));
  Form.DebugFrame.GutterMenu.PopUp(Place.X, Place.Y);
  Form.DebugFrame.GutterMenu.Close;
  AssertFalse(Form.DebugFrame.GutterNextItem.Enabled);
  AssertFalse(Form.DebugFrame.GutterCursorItem.Enabled);
end;

procedure TMainFormNextStatementTests.AMoveWithoutTheButtonLetsItGo;
var
  Start: Integer;
begin
  StopInMoves;
  Start := LineOf('WriteLn(''two'')');
  Press(Start);
  DragTo(Start + 1);
  Mouse(WM_MOUSEMOVE, 0, BandX + 2, MiddleOf(Start + 2));
  AssertFalse(Form.DebugDesk.Arrow.IsDragging);
  AssertEquals(0, Moved);
  StaysAt(Start);
end;

procedure TMainFormChangeTests.ATextOfAnotherFrameIsOnlyShown;
begin
  StopInTexts;
  TypeValue(FView, 'First', StringOfChar('a', 300));
  WaitForCut('''aaa');
  ChooseValue(FView, 'First');
  Form.Controller.SelectDebugFrame(1);
  WaitForText;
  AssertFalse('it would be written into the other frame',
    Form.DebugDesk.TextFrame.ChangeButton.Visible);
  Form.DebugDesk.TextFrame.CloseButton.Click;
end;

procedure TMainFormRestartTests.ItWaitsForABuildThatRuns;
begin
  StartAtTwo;
  Put(LineOf('WriteLn(''one'')'));
  Editor.TextInsertAtCarets('  WriteLn(''zero'');'#10, False, False,
    False);
  Run('workbench.build');
  AssertEquals('it builds', Ord(aosBuilding),
    Ord(Form.Controller.OperationState));
  Run('workbench.debug.restart');
  WaitForTheRestart;
  AssertEquals('nobody is asked', 0, Dialogs.Messages.Count);
end;

procedure TMainFormRestartTests.AStartByHandForgetsIt;
begin
  StartAtTwo;
  AssertTrue(Form.Controller.RestartDebugging);
  while Form.Controller.Debugging do
  begin
    Form.Controller.Poll;
    Sleep(1);
  end;
  AssertTrue('it is started by hand', Form.Controller.StartDebugging);
  PollFor('its end', @HasRunOut);
  Wait(300);
  AssertEquals('it does not start by itself', 1, Starts);
end;

function TMainFormRestartTests.Starts: Integer;
begin
  Result := Form.Controller.DebugSessions - FSessions;
end;

function TMainFormRestartTests.HasRestarted: Boolean;
begin
  Result := (Starts > 0) and HasStopped;
end;

procedure TMainFormRestartTests.WaitForTheRestart;
var
  Row: Integer;
  Told: string;
begin
  try
    PollFor('the restart', @HasRestarted);
  except
    on E: EAssertionFailedError do
    begin
      Told := '';
      for Row := 0 to Form.Controller.OutputChannels.View(tocRun).
        RowCount - 1 do
        Told := Told + '|' + Form.Controller.OutputChannels.View(tocRun).
          RowText(Row);
      Fail(Format('%s, %d starts, state %d, line %d, output %s', [
        E.Message, Starts, Ord(Form.Controller.DebugState),
        Form.Controller.DebugStop.Line, Told]));
    end;
  end;
end;

function TMainFormRestartTests.HasFailed: Boolean;
begin
  Result := not Form.Controller.Debugging and
    (Form.Controller.OperationState = aosIdle) and
    not Form.Controller.LaunchPending and
    not Form.Controller.LastBuildSucceeded;
end;

function TMainFormRestartTests.HasRunOut: Boolean;
begin
  Result := not Form.Controller.Debugging;
  if not Result and HasStopped then
    Form.Controller.DebugContinue;
end;

function TMainFormRestartTests.IsOver: Boolean;
begin
  Result := not Form.Controller.Debugging;
end;

procedure TMainFormRestartTests.Wait(AMs: Integer);
var
  Until_: QWord;
begin
  Until_ := GetTickCount64 + QWord(AMs);
  repeat
    Form.Poll;
      Sleep(5);
  until GetTickCount64 > Until_;
end;

procedure TMainFormRestartTests.StartAtTwo;
begin
  OpenProgram('threads.lpr', 'people.pas');
  ShowWindow(1200, 900);
  Form.ClickGutterForTest(LineOf('WriteLn(''two'')') - 1);
  Run('workbench.debug.start');
  PollFor('stopping', @HasStopped);
  Form.Poll;
  FSessions := Form.Controller.DebugSessions;
end;

procedure TMainFormRestartTests.ItBeginsAnewAtTheSameBreakpoints;
var
  Line: Integer;
begin
  StartAtTwo;
  Line := Form.Controller.DebugStop.Line;
  Run('workbench.debug.stepover');
  PollFor('the step', @HasStopped);
  AssertTrue(Form.DebugFrame.RestartButton.Enabled);
  Form.DebugFrame.RestartButton.Click;
  WaitForTheRestart;
  AssertEquals(Line, Form.Controller.DebugStop.Line);
  AssertEquals(Ord(dsrBreakpoint), Ord(Form.Controller.DebugStop.Reason));
  PollFor('its end', @HasRunOut);
  Wait(300);
  AssertEquals('it starts once', 1, Starts);
end;

procedure TMainFormRestartTests.ARunningProgramIsRestarted;
var
  Line: Integer;
begin
  StartAtTwo;
  Line := Form.Controller.DebugStop.Line;
  Form.Controller.DebugContinue;
  Press(VK_F5, [ssCtrl, ssShift]);
  AssertTrue('the key is taken', Taken);
  WaitForTheRestart;
  AssertEquals(Line, Form.Controller.DebugStop.Line);
end;

procedure TMainFormRestartTests.AChangedSourceIsBuiltFirst;
var
  Line: Integer;
begin
  StartAtTwo;
  Line := LineOf('WriteLn(''one'')');
  Put(Line);
  Editor.TextInsertAtCarets('  WriteLn(''zero'');'#10, False, False,
    False);
  Run('workbench.debug.restart');
  WaitForTheRestart;
  AssertEquals('the breakpoint went down with its line', Line + 2,
    Form.Controller.DebugStop.Line);
end;

procedure TMainFormRestartTests.NothingStartsWhenTheBuildFails;
begin
  StartAtTwo;
  Put(LineOf('WriteLn(''one'')'));
  Editor.TextInsertAtCarets('  NoSuchThing;'#10, False, False, False);
  Run('workbench.debug.restart');
  PollFor('the failed build', @HasFailed);
  Wait(300);
  AssertEquals('nothing starts', 0, Starts);
  AssertFalse(Form.Controller.Debugging);
end;

procedure TMainFormRestartTests.StoppingAfterwardsWins;
begin
  StartAtTwo;
  Run('workbench.debug.restart');
  Form.Controller.StopDebugging;
  PollFor('the end', @IsOver);
  Wait(300);
  AssertEquals('nothing starts', 0, Starts);
end;

procedure TMainFormRestartTests.WithoutASessionThereIsNothingToRestart;
begin
  OpenProgram('threads.lpr', 'people.pas');
  Form.Poll;
  AssertFalse(Command('workbench.debug.restart').Enabled);
  AssertFalse(Form.DebugFrame.RestartButton.Enabled);
  AssertFalse(Form.Controller.RestartDebugging);
end;

initialization
  RegisterTest(TMainFormNextStatementTests);
  RegisterTest(TMainFormChangeTests);
  RegisterTest(TMainFormRestartTests);
end.
