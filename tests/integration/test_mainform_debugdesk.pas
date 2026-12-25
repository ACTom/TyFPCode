unit test_mainform_debugdesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_window_support;

type
  TMainFormDebugDeskTests = class(TTyCommandWindowTestCase)
  private
    FSeenEpoch: Integer;
    FWanted: string;
    function BreakpointTexts: string;
    function BuildIsOver: Boolean;
    function HasEnded: Boolean;
    function HasMessage: Boolean;
    function HasStopped: Boolean;
    function StackWeight(ARow: Integer): Integer;
    function VariableOf(const AName: string): string;
    function WatchIsWanted: Boolean;
    function WatchTexts: string;
    function LastMessage: string;
    function LineOf(const ASnippet: string): Integer;
    function VariableIsWanted: Boolean;
    procedure OpenProgram;
  protected
    procedure TearDown; override;
  published
    procedure RunToCursorStartsTheProgramAndStopsThere;
    procedure ABuildThatFailsForgetsTheCursor;
    procedure WatchesAndVariablesAreChangedInTheView;
    procedure AnEditIsNotTakenAwayByARefresh;
    procedure AConditionIsSetInTheDialog;
    procedure AnExceptionIsIgnoredFromItsBanner;
    procedure ACrashIsNotOfferedToBeIgnored;
    procedure ALineWithoutCodeIsToldAtTheStart;
    procedure ALineWithoutCodeIsToldAtAStop;
    procedure BreakpointsAndWatchesAreKept;
    procedure TheGutterMenuTurnsABreakpointOff;
    procedure TheGutterMenuIsAboutTheLineUnderIt;
    procedure TheBreakpointListLeadsToTheLine;
  end;

implementation

uses
  LCLType, Menus, Types, ATStringProc, Graphics, tyControls.Types, tyControls.ValueListEditor, tyControls.Grid,
  tyControls.CheckListBox, tyControls.ExPanel, tyfpcode.app.controller,
  tyfpcode.app.preferences,
  tyfpcode.debug.breakpointdetail, tyfpcode.debug.client,
  tyfpcode.debug.payload, tyfpcode.ui.debugdesk, tyfpcode.ui.debugframe,
  test_support;

type
  TValueListAccess = class(TTyValueListEditor);

const
  Source = 'program generated;'#10#10'{$mode objfpc}{$H+}'#10#10'uses'#10 +
    '  SysUtils;'#10#10'type'#10'  EMine = class(Exception);'#10#10 +
    'procedure Work(ACount: Integer);'#10'var'#10 +
    '  Index, Total: Integer;'#10'begin'#10'  Total := 0;'#10 +
    '  for Index := 1 to ACount do'#10'    Total := Total + Index;'#10 +
    '  WriteLn(''total '', Total);'#10'  try'#10 +
    '    raise EMine.Create(''first'');'#10'  except'#10'  end;'#10 +
    '  try'#10'    raise EMine.Create(''second'');'#10'  except'#10 +
    '  end;'#10'  WriteLn(''end'');'#10'end;'#10#10'begin'#10 +
    '  Work(5);'#10'end.'#10;

procedure TMainFormDebugDeskTests.TearDown;
begin
  if Assigned(Form) and Form.Controller.Debugging then
  begin
    Form.Controller.StopDebugging;
    PollFor('the end of the program', @HasEnded);
  end;
  inherited TearDown;
end;

function TMainFormDebugDeskTests.LineOf(const ASnippet: string): Integer;
begin
  Result := Length(string(Copy(Source, 1, Pos(ASnippet, Source))).Split(
    [#10]));
end;

procedure TMainFormDebugDeskTests.OpenProgram;
begin
  CopyTestFile(LpiFixturePath('lazarus_generated.lpi'), Root + 'demo.lpi');
  AssertTrue('the project opens', Form.OpenDocument(Root + 'demo.lpi'));
  Open('generated.lpr', Source);
  FSeenEpoch := 0;
end;

function TMainFormDebugDeskTests.HasStopped: Boolean;
begin
  Result := (Form.Controller.DebugState = dcsStopped) and
    (Length(Form.Controller.DebugVariables) > 0) and
    (Form.Controller.DebugStop.Line > 0);
  if Form.Controller.DebugState = dcsFailed then
    Fail(Form.Controller.DebugReason);
end;

function TMainFormDebugDeskTests.HasEnded: Boolean;
begin
  Result := not Form.Controller.Debugging;
end;

function TMainFormDebugDeskTests.StackWeight(ARow: Integer): Integer;
var
  Alignment: TAlignment;
  Fill: TTyFill;
  Font: string;
  Ink: TTyColor;
  Layout: TTextLayout;
  Size: Integer;
begin
  Fill := Default(TTyFill);
  Ink := Default(TTyColor);
  Font := '';
  Size := 0;
  Alignment := taLeftJustify;
  Layout := tlCenter;
  Result := 400;
  Form.DebugFrame.StackGrid.OnGetCellStyle(nil, 0, ARow, Fill, Ink, Font,
    Size, Result, Alignment, Layout);
end;

function TMainFormDebugDeskTests.VariableOf(const AName: string): string;
var
  Variable: TTyDebugVariable;
begin
  Result := '';
  for Variable in Form.Controller.DebugVariables do
    if SameText(Variable.Name, AName) then
      Exit(Variable.Value);
end;

function TMainFormDebugDeskTests.WatchTexts: string;
var
  Row: Integer;
begin
  Result := '';
  for Row := 0 to Form.DebugFrame.WatchesEditor.RowCount - 1 do
    Result := Result + Form.DebugFrame.WatchesEditor.Keys[Row] + '=' +
      Form.DebugFrame.WatchesEditor.ValueFromIndex[Row] + '|';
end;

function TMainFormDebugDeskTests.WatchIsWanted: Boolean;
begin
  Result := WatchTexts = FWanted;
end;

function TMainFormDebugDeskTests.VariableIsWanted: Boolean;
begin
  Result := HasStopped and (VariableOf('Index') = FWanted);
end;

function TMainFormDebugDeskTests.BreakpointTexts: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to Form.DebugFrame.BreakpointsList.Items.Count - 1 do
  begin
    if not Form.DebugFrame.BreakpointsList.Checked[Index] then
      Result := Result + 'off ';
    Result := Result + Form.DebugFrame.BreakpointsList.Items[Index] + '|';
  end;
end;

procedure TMainFormDebugDeskTests.RunToCursorStartsTheProgramAndStopsThere;
begin
  OpenProgram;
  Put(LineOf('WriteLn(''total'));
  Press(VK_F4, []);
  PollFor('stopping at the cursor', @HasStopped);
  AssertEquals('for the cursor', Ord(dsrCursor),
    Ord(Form.Controller.DebugStop.Reason));
  AssertEquals('at its line', LineOf('WriteLn(''total'),
    Form.Controller.DebugStop.Line);
  AssertEquals('the loop has run', '15', VariableOf('Total'));
  AssertEquals('no breakpoint is left', '', BreakpointTexts);
end;

procedure TMainFormDebugDeskTests.ABuildThatFailsForgetsTheCursor;
begin
  OpenProgram;
  Editor.Strings.Lines[LineOf('Work(5)') - 1] := '  Work(5) nonsense;';
  Editor.Update(True);
  Editor.DoEventChange;
  Put(LineOf('WriteLn(''total'));
  Press(VK_F4, []);
  PollFor('the failed build', @BuildIsOver);
  AssertFalse('nothing runs', Form.Controller.Debugging);
  Editor.Strings.Lines[LineOf('Work(5)') - 1] := '  Work(5);';
  Editor.Update(True);
  Editor.DoEventChange;
  Run('workbench.debug.start');
  PollFor('stopping', @HasStopped);
  AssertEquals('at the exception, not where the cursor was',
    Ord(dsrException), Ord(Form.Controller.DebugStop.Reason));
end;

function TMainFormDebugDeskTests.BuildIsOver: Boolean;
begin
  Result := not Form.Controller.LaunchPending and
    (Form.Controller.OperationState = aosIdle);
end;

procedure TMainFormDebugDeskTests.WatchesAndVariablesAreChangedInTheView;
var
  Accept: Boolean;
  Index: Integer;
  Row: TTyValueRow;
  Text: string;
begin
  OpenProgram;
  Put(LineOf('Total := Total + Index'), 14);
  Run('workbench.debug.addwatch');
  Form.Poll;
  AssertEquals('the name at the caret, not evaluated yet', 'Total=|=|',
    WatchTexts);
  Form.DebugFrame.WatchesEditor.Keys[1] := 'Total * 2';
  Form.Poll;
  AssertEquals('typing in the last row adds one', 'Total=|Total * 2=|=|',
    WatchTexts);
  Run('workbench.debug.runtocursor');
  PollFor('stopping at the cursor', @HasStopped);
  FWanted := 'Total=0|Total * 2=0|=|';
  PollFor('evaluating the watches', @WatchIsWanted);
  ShowWindow(1200, 900);
  Run('workbench.debug.view');
  Picture('debug-watches');
  Row := nil;
  for Index := 0 to Form.DebugFrame.VariablesEditor.RowCount - 1 do
    if SameText(Form.DebugFrame.VariablesEditor.Keys[Index], 'Total') then
      Row := Form.DebugFrame.VariablesEditor.Row(Index);
  AssertNotNull('the variable is listed', Row);
  Text := '100';
  Accept := True;
  Form.DebugFrame.VariablesEditor.OnValueChanging(nil, Row, Text, Accept);
  FWanted := 'Total=100|Total * 2=200|=|';
  PollFor('seeing the new value', @WatchIsWanted);
  AssertEquals('with its type', '100  (LONGINT)',
    Form.DebugFrame.WatchesEditor.Row(0).EffectiveValue);
  Form.DebugFrame.WatchesEditor.ValueFromIndex[0] := '7';
  FWanted := 'Total=7|Total * 2=14|=|';
  PollFor('changing it in the watches', @WatchIsWanted);
  Form.DebugFrame.WatchesEditor.ValueFromIndex[0] := 'nonsense';
  PollFor('the refusal', @HasMessage);
  AssertTrue(Dialogs.Messages.Text, Pos('nonsense',
    Dialogs.Messages.Text) > 0);
  AssertTrue('F2 or a double click may edit',
    not Form.DebugFrame.VariablesEditor.ReadOnly);
end;

procedure TMainFormDebugDeskTests.AnEditIsNotTakenAwayByARefresh;
begin
  OpenProgram;
  Form.Controller.AddWatch('Total');
  ShowWindow(1200, 900);
  Run('workbench.debug.view');
  Form.Poll;
  Put(2);
  Run('workbench.debug.addwatch');
  AssertEquals('the empty row is ready for an expression', 1,
    Form.DebugFrame.WatchesEditor.EditingRow);
  AssertTrue('in its first column',
    Form.DebugFrame.WatchesEditor.IsEditingKey);
  Form.Controller.AddWatch('Index');
  Form.Poll;
  AssertEquals('it stays open', 1,
    Form.DebugFrame.WatchesEditor.EditingRow);
  TValueListAccess(Form.DebugFrame.WatchesEditor).EndEdit(False);
  Form.Poll;
  AssertEquals('then the list is brought up to date', 'Total=|Index=|=|',
    WatchTexts);
end;

procedure TMainFormDebugDeskTests.AConditionIsSetInTheDialog;
begin
  OpenProgram;
  Put(LineOf('Total := Total + Index'));
  Press(VK_F5, []);
  Run('workbench.debug.breakpointproperties');
  AssertTrue('the dialog opens', Form.DebugDesk.Dialog.Visible);
  AssertTrue('with what it is',
    Form.DebugDesk.Properties.EnabledCheck.Checked);
  Form.DebugDesk.Properties.ConditionEdit.Text := 'Index > 2';
  Form.DebugDesk.Properties.PassEdit.Value := 1;
  KeepPictureOf(Form.DebugDesk.Dialog, 'debug-breakpoint');
  Form.DebugDesk.Properties.OkButton.Click;
  AssertFalse('OK closes it', Form.DebugDesk.Dialog.Visible);
  Form.Poll;
  AssertEquals('the list says so', Format('generated.lpr:%d  when Index > 2'
    + '  after 1 times|', [LineOf('Total := Total + Index')]),
    BreakpointTexts);
  Run('workbench.debug.start');
  FWanted := '4';
  PollFor('stopping when the condition held twice', @VariableIsWanted);
  AssertEquals('at the breakpoint', Ord(dsrBreakpoint),
    Ord(Form.Controller.DebugStop.Reason));
end;

function TMainFormDebugDeskTests.HasMessage: Boolean;
begin
  Result := Dialogs.Messages.Count > 0;
end;

procedure TMainFormDebugDeskTests.AnExceptionIsIgnoredFromItsBanner;
begin
  OpenProgram;
  Run('workbench.debug.start');
  PollFor('stopping at the exception', @HasStopped);
  Form.Poll;
  AssertEquals('the banner names its class', 'EMine',
    Form.DebugFrame.StopAlert.Message);
  AssertEquals('and what it says', 'first',
    Form.DebugFrame.StopAlert.Description);
  AssertTrue('it is shown', Form.DebugFrame.StopAlert.Visible);
  AssertTrue('the frame that raised it is chosen, not the run time library',
    Pos('WORK', UpperCase(Form.Controller.DebugFrames[
    Form.Controller.DebugFrame].FunctionName)) > 0);
  AssertTrue('which is not the innermost one', Form.Controller.DebugFrame > 0);
  AssertTrue('and bold in the stack', StackWeight(
    Form.Controller.DebugFrame) > StackWeight(0));
  AssertEquals('with its variables', '15', VariableOf('Total'));
  ShowWindow(1200, 900);
  Run('workbench.debug.view');
  Picture('debug-exception');
  AssertTrue('the command does what the button does',
    Command('workbench.debug.ignoreexception').Enabled);
  Form.DebugFrame.StopAlert.OnAction(nil,
    Form.DebugFrame.StopAlert.Actions[0]);
  PollFor('the end, past the second one', @HasEnded);
  AssertEquals(DebugDeskNoException,
    Command('workbench.debug.ignoreexception').Reason);
  AssertTrue('it is in the settings', Pos('EMine',
    Form.Preferences.Value(PrefDebugIgnored)) > 0);
  AssertTrue('with those that were there', Pos('EAbort',
    Form.Preferences.Value(PrefDebugIgnored)) > 0);
end;

procedure TMainFormDebugDeskTests.ACrashIsNotOfferedToBeIgnored;
begin
  OpenProgram;
  Editor.Strings.Lines[LineOf('Total := 0') - 1] :=
    '  Total := PInteger(nil)^;';
  Editor.Update(True);
  Editor.DoEventChange;
  Run('workbench.debug.start');
  PollFor('stopping at the crash', @HasStopped);
  Form.Poll;
  AssertTrue('it is told', Form.DebugFrame.StopAlert.Visible);
  AssertEquals('to ignore it would change nothing', 0,
    Form.DebugFrame.StopAlert.Actions.Count);
  AssertFalse(Command('workbench.debug.ignoreexception').Enabled);
end;

procedure TMainFormDebugDeskTests.ALineWithoutCodeIsToldAtTheStart;
begin
  OpenProgram;
  Put(LineOf('type'));
  Press(VK_F4, []);
  PollFor('the message', @HasMessage);
  AssertTrue(LastMessage, Pos('has no code', LastMessage) > 0);
end;

procedure TMainFormDebugDeskTests.ALineWithoutCodeIsToldAtAStop;
begin
  OpenProgram;
  Put(LineOf('WriteLn(''total'));
  Press(VK_F4, []);
  PollFor('stopping at the cursor', @HasStopped);
  Put(LineOf('type'));
  Press(VK_F4, []);
  PollFor('the message', @HasMessage);
  AssertTrue(LastMessage, Pos('has no code', LastMessage) > 0);
  AssertTrue('it still stands there', HasStopped);
end;

function TMainFormDebugDeskTests.LastMessage: string;
begin
  Result := Dialogs.Messages[Dialogs.Messages.Count - 1];
end;

procedure TMainFormDebugDeskTests.BreakpointsAndWatchesAreKept;
var
  Detail: TTyBreakpointDetail;
begin
  OpenProgram;
  Detail := PlainBreakpoint;
  Detail.Enabled := False;
  Detail.Condition := 'Index = 3';
  Form.Controller.SetBreakpointDetail(Root + 'generated.lpr', 17, Detail);
  Form.Controller.AddWatch('Total');
  Form.Poll;
  AssertEquals('off generated.lpr:17  when Index = 3|', BreakpointTexts);
  Restart;
  AssertTrue('the project opens again', Form.OpenDocument(Root +
    'demo.lpi'));
  Form.Poll;
  AssertEquals('the breakpoint is kept',
    'off generated.lpr:17  when Index = 3|', BreakpointTexts);
  AssertEquals('and the watch', 'Total=|=|', WatchTexts);
end;

procedure TMainFormDebugDeskTests.TheGutterMenuTurnsABreakpointOff;
var
  Line: Integer;
begin
  OpenProgram;
  Line := LineOf('Total := Total + Index');
  Form.DebugDesk.SetGutterLine(Line);
  Form.DebugFrame.GutterToggleItem.OnClick(nil);
  Form.Poll;
  AssertEquals('it is set', Format('generated.lpr:%d|', [Line]),
    BreakpointTexts);
  Form.DebugFrame.GutterEnableItem.OnClick(nil);
  Form.Poll;
  AssertEquals('it is off', Format('off generated.lpr:%d|', [Line]),
    BreakpointTexts);
  Form.DebugFrame.BreakpointsList.Checked[0] := True;
  Form.DebugFrame.BreakpointsList.OnClickCheck(nil);
  AssertTrue('its check turns it on again', Form.Controller.BreakpointDetail(
    Root + 'generated.lpr', Line).Enabled);
  Form.DebugFrame.GutterToggleItem.OnClick(nil);
  Form.Poll;
  AssertEquals('it is gone', '', BreakpointTexts);
end;

procedure TMainFormDebugDeskTests.TheGutterMenuIsAboutTheLineUnderIt;
var
  Detail: TTyBreakpointDetail;
  Menu: TPopupMenu;

  procedure OpenAt(ALine: Integer);
  var
    Place: TATPoint;
    Spot: TPoint;
  begin
    Place := Editor.CaretPosToClientPos(Point(0, ALine - 1));
    Spot := Editor.ClientToScreen(Point(4, Place.Y + 2));
    Menu.PopUp(Spot.X, Spot.Y);
    Menu.Close;
  end;

begin
  OpenProgram;
  Detail := PlainBreakpoint;
  Detail.Enabled := False;
  Form.Controller.ToggleBreakpoint(Root + 'generated.lpr', 15);
  Form.Controller.SetBreakpointDetail(Root + 'generated.lpr', 17, Detail);
  ShowWindow(1200, 900);
  Form.Poll;
  Picture('debug-gutter');
  AssertTrue('a click with the right button on the mark opens it',
    Editor.PopupGutterBm = Form.DebugFrame.GutterMenu);
  AssertTrue('and on the number', Editor.PopupGutterNum =
    Form.DebugFrame.GutterMenu);
  Menu := Form.DebugFrame.GutterMenu;
  OpenAt(15);
  AssertTrue('a breakpoint that is on', Form.DebugFrame.GutterEnableItem.
    Enabled and Form.DebugFrame.GutterEnableItem.Checked);
  OpenAt(17);
  AssertTrue('one that is off', Form.DebugFrame.GutterEnableItem.Enabled and
    not Form.DebugFrame.GutterEnableItem.Checked);
  OpenAt(20);
  AssertFalse('a line without one',
    Form.DebugFrame.GutterEnableItem.Enabled);
  Form.DebugFrame.GutterToggleItem.OnClick(nil);
  AssertTrue('the entry sets it there', Form.Controller.Breakpoints.HasMark(
    Root + 'generated.lpr', 20));
end;

procedure TMainFormDebugDeskTests.TheBreakpointListLeadsToTheLine;
begin
  OpenProgram;
  Form.Controller.ToggleBreakpoint(Root + 'generated.lpr', 17);
  Form.Controller.ToggleBreakpoint(Root + 'generated.lpr', 20);
  Form.Poll;
  Form.DebugFrame.BreakpointsList.ItemIndex := 1;
  Form.DebugFrame.BreakpointsList.OnDblClick(nil);
  AssertEquals('the caret goes there', 19, Editor.Carets[0].PosY);
  Form.DebugFrame.BreakpointsMenu.OnPopup(Form.DebugFrame.BreakpointsMenu);
  AssertTrue('the menu works', Form.DebugFrame.RemoveItem.Enabled);
  Form.DebugFrame.RemoveItem.OnClick(nil);
  Form.Poll;
  AssertEquals('generated.lpr:17|', BreakpointTexts);
  Form.DebugFrame.RemoveAllItem.OnClick(nil);
  Form.Poll;
  AssertEquals('', BreakpointTexts);
end;

initialization
  RegisterTest(TMainFormDebugDeskTests);
end.
