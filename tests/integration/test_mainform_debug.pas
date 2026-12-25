unit test_mainform_debug;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, LCLType, fpcunit, testregistry, ATSynEdit,
  ATSynEdit_Commands,
  tyControls.ToolWindows, tyControls.TreeView, tyControls.ToolBar,
  tyfpcode.core.settings, tyfpcode.core.workspace, tyfpcode.mainform, tyfpcode.app.commands,
  tyfpcode.app.controller, tyfpcode.debug.client, tyfpcode.ui.debugframe,
  tyfpcode.ui.editormarks,
  test_support;

type
  TMainFormDebugTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function CodeEditor: TATSynEdit;
    function MarkKindAt(ALine: Integer): Integer;
    function WriteUnit(const AName, AText: string): string;
    function DriveUntil(AState: TTyDebugClientState): Boolean;
    procedure DriveUntilFramesArrive;
    procedure PressKey(AKey: Word; AShift: TShiftState);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheRunAndDebugViewSitsInTheSideBar;
    procedure AGutterClickTogglesABreakpointAndMarksIt;
    procedure F5TogglesABreakpointOnTheCaretLine;
    procedure CtrlSSavesTheActiveDocument;
    procedure TheDebugCommandsWaitForASession;
    procedure DebuggingInTheWindowShowsTheLineStackAndLocals;
  end;

implementation

const
  DebugTimeoutMs = QWord(120000);

procedure TMainFormDebugTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-dbgform-'));
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormDebugTests.TearDown;
var
  FailedPath, StateDirectory: string;
  Removed: Boolean;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 30000, FailedPath);
  inherited TearDown;
  AssertTrue('the debug form test tree is removed: ' + FailedPath, Removed);
end;

function TMainFormDebugTests.CodeEditor: TATSynEdit;
begin
  Result := FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit;
end;

function TMainFormDebugTests.MarkKindAt(ALine: Integer): Integer;
var
  Index: Integer;
begin
  Index := CodeEditor.Strings.Bookmarks.Find(ALine - 1);
  if Index < 0 then
    Exit(0);
  Result := CodeEditor.Strings.Bookmarks[Index]^.Data.Kind;
end;

function TMainFormDebugTests.WriteUnit(const AName, AText: string): string;
begin
  Result := FRoot + AName;
  WriteTestFile(Result, AText);
end;

function TMainFormDebugTests.DriveUntil(AState: TTyDebugClientState): Boolean;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + DebugTimeoutMs;
  while (FForm.Controller.DebugState <> AState) and
    (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(10);
  end;
  FForm.Poll;
  Result := FForm.Controller.DebugState = AState;
end;

procedure TMainFormDebugTests.DriveUntilFramesArrive;
var
  Deadline: QWord;
begin
  Deadline := GetTickCount64 + DebugTimeoutMs;
  while ((Length(FForm.Controller.DebugFrames) = 0) or
    (Length(FForm.Controller.DebugValues.Locals.Roots) = 0)) and
    (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(10);
  end;
  FForm.Poll;
end;

procedure TMainFormDebugTests.PressKey(AKey: Word; AShift: TShiftState);
var
  Key: Word;
begin
  Key := AKey;
  FForm.OnKeyDown(FForm, Key, AShift);
  AssertEquals('the shortcut is consumed', 0, Key);
end;

procedure TMainFormDebugTests.TheRunAndDebugViewSitsInTheSideBar;
var
  Window: TComponent;
begin
  Window := FindOwnedComponent(FForm, 'DebugWin');
  AssertTrue('a Run and Debug tool window exists', Window is TTyToolWindow);
  AssertEquals('named for what it does', DebugWindowCaption,
    TTyToolWindow(Window).Caption);
  AssertTrue('its view is a designer frame', Assigned(FForm.DebugFrame));
  AssertTrue('inside the tool window',
    FForm.DebugFrame.Parent = TTyToolWindow(Window));
  AssertTrue('locals in a tree that opens',
    FForm.DebugFrame.Locals.ValuesTree is TTyTreeView);
  AssertEquals('with a name, a value and a type', 3,
    FForm.DebugFrame.Locals.ValuesTree.Header.Columns.Count);
  AssertTrue('watches in another',
    FForm.DebugFrame.Watch.ValuesTree is TTyTreeView);
  AssertTrue('the stack in a tree with columns',
    FForm.DebugFrame.StackTree is TTyTreeView);
  AssertTrue('commands on a toolbar', FForm.DebugFrame.DebugToolBar is
    TTyToolBar);
  AssertFalse('stepping waits for a session',
    FForm.DebugFrame.StepOverButton.Enabled);
end;

procedure TMainFormDebugTests.AGutterClickTogglesABreakpointAndMarksIt;
var
  Path: string;
begin
  Path := WriteUnit('marked.pas', 'unit marked;'#10'interface'#10 +
    'implementation'#10'end.'#10);
  AssertTrue('the unit opens', FForm.OpenDocument(Path));
  FForm.ClickGutterForTest(2);
  AssertEquals('a click sets a breakpoint', 1,
    Length(FForm.Controller.BreakpointLines(Path)));
  AssertEquals('on the clicked line', 3,
    FForm.Controller.BreakpointLines(Path)[0]);
  FForm.Poll;
  AssertEquals('the gutter marks it', EditorMarkBreakpoint, MarkKindAt(3));
  FForm.ClickGutterForTest(2);
  FForm.Poll;
  AssertEquals('a second click clears it', 0,
    Length(FForm.Controller.BreakpointLines(Path)));
  AssertEquals('and its mark', 0, MarkKindAt(3));
end;

procedure TMainFormDebugTests.F5TogglesABreakpointOnTheCaretLine;
var
  Path: string;
begin
  Path := WriteUnit('caret.pas', 'unit caret;'#10'interface'#10 +
    'implementation'#10'end.'#10);
  AssertTrue('the unit opens', FForm.OpenDocument(Path));
  CodeEditor.DoCaretSingle(0, 1);
  PressKey(VK_F5, []);
  AssertEquals('F5 sets a breakpoint', 1,
    Length(FForm.Controller.BreakpointLines(Path)));
  AssertEquals('on the caret''s line', 2,
    FForm.Controller.BreakpointLines(Path)[0]);
end;

procedure TMainFormDebugTests.CtrlSSavesTheActiveDocument;
var
  Path: string;
begin
  Path := WriteUnit('saved.pas', 'unit saved;'#10'interface'#10 +
    'implementation'#10'end.'#10);
  AssertTrue('the unit opens', FForm.OpenDocument(Path));
  CodeEditor.DoCaretSingle(0, 0);
  CodeEditor.DoCommand(cCommand_TextInsert, TATCommandInvoke.Internal,
    UnicodeString('{typed}'));
  FForm.Poll;
  AssertTrue('the document is modified', FForm.Controller.Document.Modified);
  PressKey(VK_S, [ssCtrl]);
  AssertFalse('Ctrl+S saves it', FForm.Controller.Document.Modified);
  AssertTrue('to disk', Pos('{typed}unit saved;',
    string(ReadTestFile(Path))) > 0);
end;

procedure TMainFormDebugTests.TheDebugCommandsWaitForASession;
var
  Details, Titles: TStringArray;
  Found, Index: Integer;
begin
  FForm.FilterCommandCenter(CommandTitleDebugStepOver);
  Titles := FForm.QuickPickTitlesForTest;
  Details := FForm.QuickPickDetailsForTest;
  Found := -1;
  for Index := 0 to High(Titles) do
    if Titles[Index] = CommandTitleDebugStepOver then
      Found := Index;
  AssertTrue('the Command Center offers Step Over', Found >= 0);
  AssertTrue('and says it waits for a stopped program: ' + Details[Found],
    Pos(CommandDebugNeedsAStop, Details[Found]) > 0);
end;

procedure TMainFormDebugTests.DebuggingInTheWindowShowsTheLineStackAndLocals;
var
  Deadline: QWord;
  Index, Line: Integer;
  Names, ProjectPath, SourcePath: string;
begin
  ProjectPath := FRoot + 'demo.lpi';
  CopyTestFile(LpiFixturePath('lazarus_generated.lpi'), ProjectPath);
  SourcePath := WriteUnit('generated.lpr', 'program generated;'#10#10 +
    '{$mode objfpc}{$H+}'#10#10'procedure Work(ACount: Integer);'#10'var'#10 +
    '  Total: Integer;'#10'begin'#10'  Total := ACount + 1;'#10 +
    '  Total := Total * 2;'#10'  WriteLn(''total '', Total);'#10'end;'#10#10 +
    'begin'#10'  Work(4);'#10'end.'#10);
  Line := 10;
  AssertTrue('the project opens', FForm.OpenDocument(ProjectPath));
  AssertTrue('its program opens', FForm.OpenDocument(SourcePath));
  FForm.Controller.ToggleBreakpoint(SourcePath, Line);
  AssertTrue('the project builds', FForm.Controller.Build);
  Deadline := GetTickCount64 + DebugTimeoutMs;
  while (FForm.Controller.OperationState <> aosIdle) and
    (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(20);
  end;
  AssertTrue('and succeeds', FForm.Controller.LastBuildSucceeded);
  PressKey(VK_F9, [ssShift]);
  AssertTrue('Shift+F9 debugs it: ' + FForm.Controller.DebugReason,
    FForm.Controller.Debugging);
  AssertTrue('the program stops', DriveUntil(dcsStopped));
  DriveUntilFramesArrive;
  AssertEquals('the gutter marks the current line', EditorMarkCurrent or
    EditorMarkBreakpoint, MarkKindAt(Line));
  AssertTrue('the stack shows the routine: ' +
    FForm.DebugFrame.StackCellText(0, 0),
    Pos('WORK', UpperCase(FForm.DebugFrame.StackCellText(0, 0))) > 0);
  AssertEquals('one grid row a frame', Length(FForm.Controller.DebugFrames),
    FForm.DebugFrame.StackCount);
  Names := '';
  for Index in FForm.Controller.DebugValues.Locals.Roots do
    Names := Names + UpperCase(FForm.DebugFrame.Locals.CellText(Index, 0)) +
      ' ';
  AssertTrue('the locals show the parameter and the local: ' + Names,
    (Pos('ACOUNT', Names) > 0) and (Pos('TOTAL', Names) > 0));
  FForm.Controller.AddWatch('ACount * 3');
  Deadline := GetTickCount64 + DebugTimeoutMs;
  while (FForm.DebugFrame.Watch.CellText(
    FForm.Controller.DebugValues.Watched.Roots[0], 1) = '') and
    (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(10);
  end;
  AssertEquals('an expression evaluates in the view', '12',
    FForm.DebugFrame.Watch.CellText(
    FForm.Controller.DebugValues.Watched.Roots[0], 1));
  FForm.DebugFrame.StepOverButton.Click;
  Deadline := GetTickCount64 + DebugTimeoutMs;
  while (FForm.Controller.DebugStop.Line = Line) and
    (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(10);
  end;
  AssertTrue('a step runs and stops', DriveUntil(dcsStopped));
  AssertEquals('the current line moves', EditorMarkCurrent, MarkKindAt(Line + 1));
  AssertEquals('leaving the breakpoint marked', EditorMarkBreakpoint,
    MarkKindAt(Line));
  FForm.DebugFrame.DebugStopButton.Click;
  Deadline := GetTickCount64 + DebugTimeoutMs;
  while FForm.Controller.Debugging and (GetTickCount64 < Deadline) do
  begin
    FForm.Poll;
    Sleep(10);
  end;
  FForm.Poll;
  AssertFalse('the stop button ends the session', FForm.Controller.Debugging);
  AssertEquals('and the current line is no longer marked', 0,
    MarkKindAt(Line + 1));
end;

initialization
  RegisterTest(TMainFormDebugTests);

end.
