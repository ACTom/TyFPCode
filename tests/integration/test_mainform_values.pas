unit test_mainform_values;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.valuetree,
  tyfpcode.ui.valuesframe, test_window_support;

type
  TMainFormDebugCase = class(TTyCommandWindowTestCase)
  protected
    FView: TTyValuesFrame;
    FWantedNode: string;
    FWantedText: string;
    FWantedWatch: string;
    function Bar: Integer;
    function HasEnded: Boolean;
    function HasStopped: Boolean;
    function HasMoved: Boolean;
    function IsRead: Boolean;
    function LineOf(const ASnippet: string): Integer;
    function Lines(AView: TTyValuesFrame; const APath: string): string;
    function NodeAt(AView: TTyValuesFrame; const APath: string): Integer;
    function RowText(AView: TTyValuesFrame; const APath: string;
      AColumn: Integer): string;
    function TextOf(const APath: string; AColumn: Integer): string;
    function TipIsRead: Boolean;
    function TextIsShown: Boolean;
    function TextWindowIsOpen: Boolean;
    procedure Expand(AView: TTyValuesFrame; const APath: string);
    procedure ExpandNow(const APath: string);
    procedure OpenProgram(const AName, AUnit: string);
    procedure OpenSource(const AName, AUnit: string;
      const ASource: RawByteString);
    procedure OpenObjects;
    procedure OpenMenuAt(AView: TTyValuesFrame; const APath: string);
    procedure StopAt(const ASnippet: string);
    procedure WaitFor(AView: TTyValuesFrame; const APath, AText: string);
  end;

  TMainFormValuesTests = class(TMainFormDebugCase)
  protected
    procedure TearDown; override;
  published
    procedure AnObjectOpensInTheSideBar;
    procedure WhatIsOpenStaysOpenAtTheNextStop;
    procedure PropertiesAreReadThroughTheirFunctions;
    procedure PropertiesWaitForAClickWhenToldTo;
    procedure ASenderIsViewedAsWhatItIs;
    procedure AnyTypeCanBeNamed;
    procedure AWatchMayBeAnyExpression;
    procedure ACutValueIsShownInFull;
    procedure TheTreesScrollAndTheirColumnsAreKept;
    procedure TheDebuggerHasItsOwnWidth;
    procedure TheEvaluateDialogOpensObjects;
    procedure ARestingMouseOpensAnObject;
    procedure AnEditEndsWithWhatItEdits;
    procedure AWatchIsTypedInTheViewItOpens;
    procedure TheMenuLeavesItsShortcutsAlone;
    procedure ALongTextIsShownInItsOwnWindow;
    procedure AFrameShowsItsOwnVariables;
    procedure ABreakpointTellsHowOftenItWasReached;
  end;

implementation

uses
  Controls, Forms, LCLType, Menus, Types, ATStringProc,
  tyControls.TreeView,
  tyControls.ToolWindows, tyfpcode.app.controller,
  tyfpcode.app.preferences, tyfpcode.debug.client,
  tyfpcode.debug.payload, tyfpcode.ui.codehints, tyfpcode.ui.debugdesk,
  tyfpcode.ui.textframe, tyfpcode.ui.valuetip, test_support;

var
  TypeToAnswer: string;

function AnswerType(var AType: string): Boolean;
begin
  AType := TypeToAnswer;
  Result := True;
end;

procedure TMainFormValuesTests.TearDown;
begin
  AskForType := @AskTypeInDialog;
  inherited TearDown;
end;

function TMainFormDebugCase.LineOf(const ASnippet: string): Integer;
var
  Lines_: TStringList;
begin
  Lines_ := TStringList.Create;
  try
    Lines_.Text := EditorText;
    for Result := 1 to Lines_.Count do
      if Pos(ASnippet, Lines_[Result - 1]) > 0 then
        Exit;
  finally
    Lines_.Free;
  end;
  Fail('no line has ' + ASnippet);
end;

procedure TMainFormDebugCase.OpenProgram(const AName, AUnit: string);
begin
  OpenSource(AName, AUnit, ReadTestFile(DebugFixturePath(AName)));
end;

procedure TMainFormDebugCase.OpenSource(const AName, AUnit: string;
  const ASource: RawByteString);
var
  Text: string;
begin
  Text := ReadTestFile(LpiFixturePath('lazarus_generated.lpi'));
  Text := StringReplace(Text, 'generated.lpr', AName, [rfReplaceAll]);
  MakeFile('demo.lpi', StringReplace(Text, '  </CompilerOptions>',
    '    <Linking>'#10'      <Debugging>'#10 +
    '        <DebugInfoType Value="dsDwarf3"/>'#10 +
    '      </Debugging>'#10'    </Linking>'#10'  </CompilerOptions>', []));
  MakeFile(AUnit, ReadTestFile(DebugFixturePath(AUnit)));
  AssertTrue('the project opens', Form.OpenDocument(Root + 'demo.lpi'));
  Open(AName, ASource);
  FView := Form.DebugFrame.Locals;
end;

procedure TMainFormDebugCase.OpenObjects;
begin
  OpenProgram('objects.lpr', 'shapes.pas');
end;

function TMainFormDebugCase.HasStopped: Boolean;
begin
  Result := (Form.Controller.DebugState = dcsStopped) and
    (Length(Form.Controller.DebugFrames) > 0) and
    not Form.Controller.DebugValues.IsWaiting;
end;

function TMainFormDebugCase.HasMoved: Boolean;
begin
  Result := HasStopped and (Form.Controller.DebugStop.Line <>
    LineOf('AShape.Count := Turn;'));
end;

procedure TMainFormDebugCase.StopAt(const ASnippet: string);
begin
  ShowWindow(1200, 900);
  Put(LineOf(ASnippet));
  Run('workbench.debug.runtocursor');
  PollFor('stopping', @HasStopped);
  Form.Poll;
end;

function TMainFormDebugCase.NodeAt(AView: TTyValuesFrame;
  const APath: string): Integer;
var
  Candidate: Integer;
  Candidates: TTyNodeIds;
  Part: string;
begin
  Result := -1;
  Candidates := AView.Model.Roots;
  for Part in APath.Split(['|']) do
  begin
    Result := -1;
    for Candidate in Candidates do
      if SameText(AView.CellText(Candidate, NameColumn), Part) then
      begin
        Result := Candidate;
        Break;
      end;
    if Result < 0 then
      Exit;
    Candidates := AView.Model.ChildrenOf(Result);
  end;
end;

function TMainFormDebugCase.RowText(AView: TTyValuesFrame;
  const APath: string; AColumn: Integer): string;
var
  Found: Integer;
begin
  Found := NodeAt(AView, APath);
  if Found < 0 then
    Exit('<none>');
  Result := AView.CellText(Found, AColumn);
end;

function TMainFormDebugCase.TextOf(const APath: string;
  AColumn: Integer): string;
begin
  Result := RowText(FView, APath, AColumn);
end;

function TMainFormDebugCase.Lines(AView: TTyValuesFrame;
  const APath: string): string;
var
  Child: Integer;
begin
  Result := '';
  for Child in AView.Model.ChildrenOf(NodeAt(AView, APath)) do
    Result := Trim(Result + ' ' + AView.CellText(Child, NameColumn));
end;

function TMainFormDebugCase.IsRead: Boolean;
begin
  Result := (NodeAt(FView, FWantedNode) >= 0) and
    (RowText(FView, FWantedNode, ValueColumn) = FWantedText);
end;

procedure TMainFormDebugCase.WaitFor(AView: TTyValuesFrame; const APath,
  AText: string);
begin
  FView := AView;
  FWantedNode := APath;
  FWantedText := AText;
  try
    PollFor(APath + ' = ' + AText, @IsRead);
  except
    on E: EAssertionFailedError do
      Fail(E.Message + ', it is ' + RowText(AView, APath, ValueColumn));
  end;
end;

procedure TMainFormDebugCase.ExpandNow(const APath: string);
var
  Tree: TTyTreeView;
begin
  FView.Render;
  FView.SelectId(NodeAt(FView, APath));
  Tree := FView.ValuesTree;
  AssertTrue(APath + ' is in the tree', Assigned(Tree.FocusedNode));
  Tree.Expanded[Tree.FocusedNode] := True;
end;

function TMainFormDebugCase.TextIsShown: Boolean;
begin
  Result := (NodeAt(FView, FWantedNode) >= 0) and
    FView.Model.Node(NodeAt(FView, FWantedNode)).IsKnown and
    not Form.Controller.DebugValues.IsWaiting;
end;

procedure TMainFormDebugCase.Expand(AView: TTyValuesFrame;
  const APath: string);
begin
  FView := AView;
  ExpandNow(APath);
  FWantedNode := APath;
  PollFor('opening ' + APath, @TextIsShown);
end;

procedure TMainFormDebugCase.OpenMenuAt(AView: TTyValuesFrame;
  const APath: string);
var
  Node: PTyTreeNode;
  Place: TPoint;
  Row: Integer;
  Tree: TTyTreeView;
begin
  AView.Render;
  AView.SelectId(NodeAt(AView, APath));
  Tree := AView.ValuesTree;
  Node := Tree.FocusedNode;
  AssertTrue(APath + ' is in the tree', Assigned(Node));
  Tree.ScrollIntoView(Node);
  for Row := 0 to Tree.ClientHeight - 1 do
    if Tree.GetNodeAt(20, Row) = Node then
    begin
      Place := Tree.ClientToScreen(Point(20, Row + 2));
      AView.ValuesMenu.PopUp(Place.X, Place.Y);
      AView.ValuesMenu.Close;
      Exit;
    end;
  Fail(APath + ' is not in sight');
end;

procedure TMainFormValuesTests.AnObjectOpensInTheSideBar;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  AssertTrue('the view came forward', Form.DebugDesk.IsInSight);
  AssertEquals('{TSquare}', TextOf('Sender', ValueColumn));
  AssertEquals('declared and real', 'TObject {TSquare}', TextOf('Sender',
    TypeColumn));
  AssertEquals('''a line''', TextOf('Line', ValueColumn));
  Expand(Form.DebugFrame.Locals, 'Sender');
  AssertEquals('Properties FCount FEdge inherited TShape', Lines(FView,
    'Sender'));
  AssertEquals('77', TextOf('Sender|FCount', ValueColumn));
  Expand(FView, 'Sender|inherited TShape');
  AssertEquals('''whole''', TextOf('Sender|inherited TShape|FName',
    ValueColumn));
  Expand(FView, 'Sender|inherited TShape|Notes');
  Expand(FView, 'Sender|inherited TShape|FPlace');
  AssertEquals('a record inside', '2',
    TextOf('Sender|inherited TShape|FPlace|Y', ValueColumn));
  Expand(FView, 'Many');
  AssertEquals('a long array in pieces', '[0..99] [100..199] [200..249]',
    Lines(FView, 'Many'));
  Picture('debug-values');
end;

procedure TMainFormValuesTests.WhatIsOpenStaysOpenAtTheNextStop;
var
  Rows: Cardinal;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  Expand(Form.DebugFrame.Locals, 'AShape');
  Expand(FView, 'AShape|inherited TShape');
  AssertEquals('3', TextOf('AShape|inherited TShape|FCount', ValueColumn));
  Rows := FView.ValuesTree.RootNodeCount;
  Run('workbench.debug.stepover');
  PollFor('the next line', @HasMoved);
  WaitFor(FView, 'AShape|inherited TShape|FCount', TextOf('Turn',
    ValueColumn));
  AssertEquals('no row went away', Rows, FView.ValuesTree.RootNodeCount);
  AssertTrue('what changed is marked', FView.Model.Node(NodeAt(FView,
    'AShape|inherited TShape|FCount')).HasChanged);
  AssertFalse('and nothing else', FView.Model.Node(NodeAt(FView,
    'AShape|inherited TShape|FName')).HasChanged);
  FView.Render;
  FView.SelectId(NodeAt(FView, 'AShape|inherited TShape|FCount'));
  AssertTrue('the row is there without opening it again',
    Assigned(FView.ValuesTree.FocusedNode));
end;

procedure TMainFormValuesTests.PropertiesAreReadThroughTheirFunctions;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  Expand(Form.DebugFrame.Locals, 'Sender');
  Expand(FView, 'Sender|Properties');
  WaitFor(FView, 'Sender|Properties|Caption', '''whole 3''');
  WaitFor(FView, 'Sender|Properties|Half', '1.5');
  WaitFor(FView, 'Sender|Properties|Area', '16');
  WaitFor(FView, 'Sender|Properties|Bad', 'raised an exception');
  AssertTrue('what fails says so', FView.Model.Node(NodeAt(FView,
    'Sender|Properties|Bad')).Line.Failed);
  Picture('debug-properties');
end;

procedure TMainFormValuesTests.PropertiesWaitForAClickWhenToldTo;
var
  Caption_: Integer;
begin
  OpenObjects;
  Form.Preferences.Toggle(PrefDebugReads);
  Form.Poll;
  StopAt('AShape.Count := Turn;');
  Expand(Form.DebugFrame.Locals, 'Sender');
  Expand(FView, 'Sender|Properties');
  Caption_ := NodeAt(FView, 'Sender|Properties|Caption');
  AssertTrue('it is not read', FView.Model.Node(Caption_).Line.Waits);
  FView.SelectId(Caption_);
  FView.ValuesTree.OnNodeClick(FView.ValuesTree,
    FView.ValuesTree.FocusedNode);
  WaitFor(FView, 'Sender|Properties|Caption', '''whole 3''');
  AssertTrue('the others still wait', FView.Model.Node(NodeAt(FView,
    'Sender|Properties|Fifth')).Line.Waits);
end;

procedure TMainFormValuesTests.ASenderIsViewedAsWhatItIs;
var
  Index: Integer;
  Offered: string;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  OpenMenuAt(Form.DebugFrame.Locals, 'Sender');
  AssertTrue('it can be viewed as something', FView.ViewAsItem.Enabled);
  Offered := '';
  for Index := 0 to FView.ViewAsItem.Count - 1 do
    Offered := Offered + FView.ViewAsItem[Index].Caption + '|';
  AssertEquals('TSquare|TShape|TInterfacedObject|TObject|-|Other Type...|',
    Offered);
  FView.ViewAsItem[1].Click;
  WaitFor(FView, 'Sender', '{TShape}');
  Expand(FView, 'Sender');
  AssertTrue(Lines(FView, 'Sender'), Pos('FShade', Lines(FView,
    'Sender')) > 0);
  OpenMenuAt(FView, 'Sender');
  for Index := 0 to FView.ViewAsItem.Count - 1 do
    if FView.ViewAsItem[Index].Caption = ValuesDeclaredType then
      FView.ViewAsItem[Index].Click;
  Form.Poll;
  WaitFor(FView, 'Sender', '{TSquare}');
  AssertEquals('and back', 'TObject {TSquare}', TextOf('Sender',
    TypeColumn));
end;

procedure TMainFormValuesTests.AnyTypeCanBeNamed;
var
  Index: Integer;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  AskForType := @AnswerType;
  TypeToAnswer := 'TShape';
  OpenMenuAt(Form.DebugFrame.Locals, 'Loose');
  for Index := FView.ViewAsItem.Count - 1 downto 0 do
    if FView.ViewAsItem[Index].Caption = ValuesOtherType then
    begin
      FView.ViewAsItem[Index].Click;
      Break;
    end;
  WaitFor(FView, 'Loose', '{TSquare}');
  Expand(FView, 'Loose');
  AssertEquals('an address becomes an object', '77', TextOf(
    'Loose|FCount', ValueColumn));
end;

procedure TMainFormValuesTests.AWatchMayBeAnyExpression;
begin
  OpenObjects;
  Form.Controller.AddWatch('TSquare(Sender).Edge * 2');
  Form.Controller.AddWatch('TShape(Sender)');
  Form.Controller.AddWatch('Turn, x');
  Form.Controller.AddWatch('AShape.Caption');
  Form.Controller.AddWatch('nonsense');
  StopAt('AShape.Count := Turn;');
  WaitFor(Form.DebugFrame.Watch, 'TSquare(Sender).Edge * 2', '8');
  WaitFor(FView, 'AShape.Caption', '''whole 3''');
  AssertEquals('hexadecimal', '$', Copy(TextOf('Turn, x', ValueColumn), 1,
    1));
  AssertEquals('the same number', StrToInt(RowText(Form.DebugFrame.Locals,
    'Turn', ValueColumn)), StrToInt(TextOf('Turn, x', ValueColumn)));
  AssertTrue('a wrong one says why', FView.Model.Node(NodeAt(FView,
    'nonsense')).Line.Failed);
  Expand(FView, 'TShape(Sender)');
  AssertEquals('77', TextOf('TShape(Sender)|FCount', ValueColumn));
  Picture('debug-watch-objects');
end;

procedure TMainFormValuesTests.ACutValueIsShownInFull;
var
  Hint: string;
  Tree: TTyTreeView;
  Narrow: Integer;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  FView := Form.DebugFrame.Locals;
  FView.Render;
  Tree := FView.ValuesTree;
  FView.SelectId(NodeAt(FView, 'Many'));
  Tree.Header.Columns[ValueColumn].Width := 40;
  Hint := '';
  Tree.OnGetHint(Tree, Tree.FocusedNode, ValueColumn, Hint);
  AssertEquals(TextOf('Many', ValueColumn), Hint);
  Narrow := Tree.Header.Columns[ValueColumn].Width;
  FView.FitColumn(ValueColumn);
  AssertTrue('the column grows to its values',
    Tree.Header.Columns[ValueColumn].Width > Narrow + 60);
  Tree.OnGetHint(Tree, Tree.FocusedNode, ValueColumn, Hint);
  AssertEquals('then nothing is cut', '', Hint);
end;

function TMainFormDebugCase.Bar: Integer;
begin
  Result := (Form.FindComponent('LeftBar') as TTyToolWindowBar).ExpandedSize;
end;

procedure TMainFormValuesTests.TheTreesScrollAndTheirColumnsAreKept;
var
  Tree: TTyTreeView;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  FView := Form.DebugFrame.Locals;
  Tree := FView.ValuesTree;
  Tree.Header.Columns[TypeColumn].Width := 700;
  Tree.OnColumnResized(Tree, TypeColumn);
  Application.ProcessMessages;
  Tree.ScrolledLeft := 200;
  AssertEquals('it scrolls to the side', 200, Tree.ScrolledLeft);
  Form.DebugFrame.Watch.ValuesTree.Header.Columns[NameColumn].Width := 210;
  Form.DebugFrame.Watch.ValuesTree.OnColumnResized(
    Form.DebugFrame.Watch.ValuesTree, NameColumn);
  Restart;
  AssertEquals('700', IntToStr(Form.DebugFrame.Locals.ValuesTree.Header.
    Columns[TypeColumn].Width));
  AssertEquals('each view has its own', 210,
    Form.DebugFrame.Watch.ValuesTree.Header.Columns[NameColumn].Width);
end;

procedure TMainFormValuesTests.TheDebuggerHasItsOwnWidth;
var
  LeftBar: TTyToolWindowBar;
begin
  ShowWindow(1200, 900);
  LeftBar := Form.FindComponent('LeftBar') as TTyToolWindowBar;
  LeftBar.ExpandedSize := 250;
  Run('workbench.debug.view');
  AssertEquals('wider at first', 360, Bar);
  LeftBar.ExpandedSize := 410;
  Run('workbench.explorer');
  AssertEquals('the others keep theirs', 250, Bar);
  Run('workbench.debug.view');
  AssertEquals('it remembers', 410, Bar);
  Run('workbench.resetlayout');
  Run('workbench.debug.view');
  AssertEquals('until the layout is reset', 360, Bar);
  LeftBar.ExpandedSize := 410;
  Run('workbench.explorer');
  LeftBar.ExpandedSize := 250;
  Run('workbench.debug.view');
  Restart;
  ShowWindow(1200, 900);
  Run('workbench.explorer');
  AssertEquals('also when it starts with the debugger', 250, Bar);
  Run('workbench.debug.view');
  AssertEquals(410, Bar);
end;

procedure TMainFormValuesTests.TheEvaluateDialogOpensObjects;
var
  Values: TTyValuesFrame;
begin
  OpenObjects;
  AssertFalse('there must be something to ask',
    Command('workbench.debug.evaluate').Enabled);
  StopAt('AShape.Count := Turn;');
  Put(LineOf('AShape.Count := Turn;'), 5);
  Press(VK_F7, [ssCtrl]);
  AssertTrue('the dialog opens', Form.DebugDesk.EvaluateDialog.Visible);
  Values := Form.DebugDesk.Evaluation.Values;
  AssertEquals('with what is under the caret', 'AShape.Count',
    Form.DebugDesk.Evaluation.ExpressionCombo.Text);
  WaitFor(Values, 'AShape.Count', '3');
  Form.DebugDesk.Evaluation.ExpressionCombo.Text := 'AShape.Scaled(5)';
  Form.DebugDesk.Evaluation.EvaluateButton.Click;
  WaitFor(Values, 'AShape.Scaled(5)', '15');
  Form.DebugDesk.Evaluation.ExpressionCombo.Text := 'Sender';
  Form.DebugDesk.Evaluation.EvaluateButton.Click;
  WaitFor(Values, 'Sender', '{TSquare}');
  FWantedNode := 'Sender';
  PollFor('it is open at once', @TextIsShown);
  AssertEquals('77', RowText(Values, 'Sender|FCount', ValueColumn));
  KeepPictureOf(Form.DebugDesk.EvaluateDialog, 'debug-evaluate');
  Form.DebugDesk.Evaluation.WatchButton.Click;
  Form.Poll;
  AssertTrue('it can be kept', NodeAt(Form.DebugFrame.Watch, 'Sender') >= 0);
  Form.DebugDesk.Evaluation.CloseButton.Click;
  AssertFalse(Form.DebugDesk.EvaluateDialog.Visible);
end;

function TMainFormDebugCase.TipIsRead: Boolean;
begin
  Result := Form.Hints.Tip.Visible and
    (NodeAt(Form.Hints.Tip.Values, FWantedWatch) >= 0) and
    (Pos('FCount', Lines(Form.Hints.Tip.Values, FWantedWatch)) > 0);
end;

procedure TMainFormValuesTests.ARestingMouseOpensAnObject;
var
  Place: TATPoint;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  FWantedWatch := 'AShape';
  Place := Editor.CaretPosToClientPos(Point(4,
    LineOf('AShape.Count := Turn;') - 1));
  Form.Hints.MouseOver(Editor, Place.X + 2, Place.Y + 4);
  PollFor('the tip', @TipIsRead);
  AssertEquals('77', RowText(Form.Hints.Tip.Values, 'AShape|FCount',
    ValueColumn));
  AssertFalse('the plain hint stays away', Form.Hints.Info.Visible);
  KeepPictureOf(Form, 'debug-tip', [Form.Hints.Tip]);
  Form.Poll;
  AssertTrue('it stays while the mouse rests', Form.Hints.Tip.Visible);
  AssertTrue('it is as high as its five rows', Form.Hints.Tip.Values.
    ValuesTree.ClientHeight >= 5 * Form.Hints.Tip.Values.ValuesTree.
    DefaultNodeHeight + Form.Hints.Tip.Values.ValuesTree.Header.Height);
  AssertTrue('in front of the editor', Form.Hints.Tip.Parent.Controls[
    Form.Hints.Tip.Parent.ControlCount - 1] = Form.Hints.Tip);
  Press(VK_ESCAPE, []);
  AssertFalse('Escape closes it', Form.Hints.Tip.Visible);
end;

function TMainFormDebugCase.TextWindowIsOpen: Boolean;
begin
  Result := Assigned(Form.DebugDesk.TextDialog) and
    Form.DebugDesk.TextDialog.Visible;
end;

procedure TMainFormValuesTests.AnEditEndsWithWhatItEdits;
var
  Tree: TTyTreeView;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  FView := Form.DebugFrame.Locals;
  Tree := FView.ValuesTree;
  WaitFor(FView, 'Turn', '299');
  FView.Render;
  FView.SelectId(NodeAt(FView, 'Turn'));
  FView.ChangeItem.Click;
  AssertTrue('a number is edited', Tree.IsEditing);
  Run('workbench.debug.stepout');
  PollFor('leaving the routine', @HasMoved);
  Form.Poll;
  AssertFalse('nothing is left to edit', Tree.IsEditing);
  AssertEquals('no message', 0, Dialogs.Messages.Count);
  Run('workbench.debug.addwatch');
  AssertTrue('a watch is typed', Form.DebugFrame.Watch.ValuesTree.IsEditing);
  Run('workbench.debug.stop');
  PollFor('the end', @HasEnded);
  Form.Poll;
  Application.ProcessMessages;
  AssertTrue('which goes on without a program',
    Form.DebugFrame.Watch.ValuesTree.IsEditing);
  AssertEquals('the stack is empty', 0, Form.DebugFrame.StackCount);
end;

function TMainFormDebugCase.HasEnded: Boolean;
begin
  Result := not Form.Controller.Debugging;
end;

procedure TMainFormValuesTests.AWatchIsTypedInTheViewItOpens;
var
  LeftBar: TTyToolWindowBar;
begin
  OpenObjects;
  ShowWindow(1200, 900);
  Run('workbench.explorer');
  Put(2);
  Press(VK_F5, [ssCtrl]);
  LeftBar := Form.FindComponent('LeftBar') as TTyToolWindowBar;
  AssertTrue('the view comes forward', LeftBar.ActiveWindow =
    Form.FindComponent('DebugWin'));
  AssertTrue('ready for an expression',
    Form.DebugFrame.Watch.ValuesTree.IsEditing);
end;

procedure TMainFormValuesTests.TheMenuLeavesItsShortcutsAlone;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  OpenMenuAt(Form.DebugFrame.Locals, 'Sender');
  AssertTrue('F2 is asked again for the next line',
    Form.DebugFrame.Locals.ChangeItem.Enabled);
  AssertTrue(Form.DebugFrame.Locals.CopyValueItem.Enabled);
end;

procedure TMainFormValuesTests.ALongTextIsShownInItsOwnWindow;
begin
  OpenObjects;
  StopAt('AShape.Count := Turn;');
  OpenMenuAt(Form.DebugFrame.Locals, 'Line');
  AssertTrue('a text has a window', FView.ShowTextItem.Enabled);
  FView.ShowTextItem.Click;
  PollFor('its window', @TextWindowIsOpen);
  AssertEquals('a line', Trim(Form.DebugDesk.TextFrame.WholeText.Text));
  Form.DebugDesk.TextDialog.Close;
  OpenMenuAt(FView, 'Long');
  FView.ShowTextItem.Click;
  PollFor('its window again', @TextWindowIsOpen);
  KeepPictureOf(Form.DebugDesk.TextDialog, 'debug-text');
  AssertEquals('all of it', 300, Length(Trim(
    Form.DebugDesk.TextFrame.WholeText.Text)));
  OpenMenuAt(FView, 'Turn');
  AssertFalse('a number has none', FView.ShowTextItem.Enabled);
end;

procedure TMainFormValuesTests.AFrameShowsItsOwnVariables;
var
  Tree: TTyTreeView;
begin
  OpenObjects;
  StopAt('Result := FEdge * FEdge;');
  AssertTrue('inside the method', NodeAt(Form.DebugFrame.Locals,
    'Self') >= 0);
  Tree := Form.DebugFrame.StackTree;
  AssertTrue('there is a caller', Form.DebugFrame.StackCount > 1);
  Tree.FocusedNode := Tree.GetNext(Tree.GetFirst);
  Tree.OnNodeDblClick(Tree, Tree.FocusedNode);
  WaitFor(Form.DebugFrame.Locals, 'Line', '''a line''');
  AssertEquals('the caller is chosen', 1, Form.DebugFrame.SelectedFrame);
  AssertTrue('its parameters are told', Pos('Look(TObject($',
    Form.DebugFrame.StackCellText(0, 1)) = 1);
  AssertEquals('without a row of zeros', 0, Pos('$0',
    Form.DebugFrame.StackCellText(0, 1)));
  AssertEquals('and its line shown', LineOf('WriteLn(''looked '''),
    Editor.Carets[0].PosY + 1);
end;

procedure TMainFormValuesTests.ABreakpointTellsHowOftenItWasReached;
begin
  OpenObjects;
  Form.Controller.ToggleBreakpoint(Root + 'objects.lpr',
    LineOf('AShape.Count := Turn;'));
  Form.Poll;
  AssertEquals('nothing before it runs', '',
    Form.DebugFrame.BreakpointCellText(2, 0));
  ShowWindow(1200, 900);
  Run('workbench.debug.start');
  PollFor('stopping', @HasStopped);
  Form.Poll;
  AssertEquals('1', Form.DebugFrame.BreakpointCellText(2, 0));
end;

initialization
  RegisterTest(TMainFormValuesTests);
end.
