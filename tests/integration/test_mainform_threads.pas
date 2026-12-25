unit test_mainform_threads;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_mainform_values;

type
  TMainFormThreadTests = class(TMainFormDebugCase)
  private
    FWantedLine: string;
    function HasStepped: Boolean;
    function IsRunning: Boolean;
    function LineIsThere: Boolean;
    function StackLine(const AName: string): Integer;
    function Told: string;
    procedure ChooseLine(const AName: string);
    procedure OpenLine(const AName: string);
    procedure StopInThreads;
    procedure WaitForLine(const AName: string);
  published
    procedure ThreadsAreListedInTheCallStack;
    procedure AFrameOfAnotherThreadShowsItsVariables;
    procedure AThreadGoesToItsOwnCode;
    procedure AStepLooksAtItsOwnThreadAgain;
    procedure ThreadsAreAskedForOnlyInSight;
    procedure ADoubleClickLeavesAThreadOpen;
    procedure WhatRunsGoesNowhere;
  end;

implementation

uses
  tyControls.TreeView, tyControls.ToolWindows, tyfpcode.debug.callstack,
  tyfpcode.debug.client, test_support;

procedure TMainFormThreadTests.StopInThreads;
begin
  OpenProgram('threads.lpr', 'people.pas');
  StopAt('before the brief one');
  WaitForLine('Waiter');
end;

function TMainFormThreadTests.StackLine(const AName: string): Integer;
begin
  for Result := 0 to Form.DebugFrame.StackCount - 1 do
    if Pos(AName, Form.DebugFrame.StackCellText(0, Result)) = 1 then
      Exit;
  Result := -1;
end;

function TMainFormThreadTests.Told: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to Form.DebugFrame.StackCount - 1 do
    if Form.DebugFrame.Stack.Lines[Index].Parent = StackRoot then
      Result := Result + Form.DebugFrame.StackCellText(0, Index) + '=' +
        Form.DebugFrame.StackCellText(1, Index) + '|';
end;

function TMainFormThreadTests.LineIsThere: Boolean;
begin
  Result := (StackLine(FWantedLine) >= 0) and
    not Form.Controller.DebugValues.IsWaiting;
end;

function TMainFormThreadTests.HasStepped: Boolean;
begin
  Result := HasStopped and (Form.Controller.DebugStop.Line <>
    LineOf('before the brief one'));
end;

procedure TMainFormThreadTests.WaitForLine(const AName: string);
begin
  FWantedLine := AName;
  PollFor(AName + ' in the call stack', @LineIsThere);
  Form.Poll;
end;

procedure TMainFormThreadTests.OpenLine(const AName: string);
var
  Tree: TTyTreeView;
begin
  Form.Poll;
  Tree := Form.DebugFrame.StackTree;
  Tree.Expanded[Form.DebugFrame.StackNode(StackLine(AName))] := True;
end;

procedure TMainFormThreadTests.ChooseLine(const AName: string);
var
  Tree: TTyTreeView;
begin
  Form.Poll;
  Tree := Form.DebugFrame.StackTree;
  Tree.FocusedNode := Form.DebugFrame.StackNode(StackLine(AName));
  AssertTrue(AName + ' is in the tree', Assigned(Tree.FocusedNode));
  Tree.OnNodeDblClick(Tree, Tree.FocusedNode);
end;

procedure TMainFormThreadTests.ThreadsAreListedInTheCallStack;
begin
  StopInThreads;
  AssertTrue(Told, Pos('Main=stopped here|TCounter=', Told) = 1);
  AssertTrue(Told, Pos('|Waiter=Execute  threads.lpr:' +
    IntToStr(LineOf('FEnd.WaitFor(INFINITE)')) + '|', Told) > 0);
  AssertTrue(Told, Pos('|System threads=', Told) > 0);
  AssertTrue('the frames of the stopped one are open',
    StackLine('Look') > 0);
  KeepPictureOf(Form, 'debug-threads');
end;

procedure TMainFormThreadTests.AFrameOfAnotherThreadShowsItsVariables;
begin
  StopInThreads;
  OpenLine('Waiter');
  WaitForLine('Execute');
  ChooseLine('Execute');
  WaitFor(Form.DebugFrame.Locals, 'Turns', '41');
  AssertTrue(Form.DebugFrame.StateLabel.Caption, Pos('looking at Waiter',
    Form.DebugFrame.StateLabel.Caption) > 0);
  AssertEquals('and its line is shown', LineOf('FEnd.WaitFor(INFINITE)'),
    Editor.Carets[0].PosY + 1);
  ChooseLine('Look');
  WaitFor(Form.DebugFrame.Locals, 'Local', '5');
  AssertEquals('back at the stopped one', 0, Pos('looking at',
    Form.DebugFrame.StateLabel.Caption));
end;

procedure TMainFormThreadTests.AThreadGoesToItsOwnCode;
begin
  StopInThreads;
  ChooseLine('Waiter');
  WaitFor(Form.DebugFrame.Locals, 'Turns', '41');
  AssertEquals(LineOf('FEnd.WaitFor(INFINITE)'),
    Editor.Carets[0].PosY + 1);
end;

procedure TMainFormThreadTests.AStepLooksAtItsOwnThreadAgain;
begin
  StopInThreads;
  ChooseLine('Waiter');
  WaitFor(Form.DebugFrame.Locals, 'Turns', '41');
  ChooseLine('Look');
  WaitFor(Form.DebugFrame.Locals, 'Local', '5');
  Run('workbench.debug.stepover');
  PollFor('the step', @HasStepped);
  Form.Poll;
  AssertTrue(Told, Pos('Main=stopped here|', Told) = 1);
end;

procedure TMainFormThreadTests.ThreadsAreAskedForOnlyInSight;
begin
  OpenProgram('threads.lpr', 'people.pas');
  Form.DebugFrame.StackSection.Collapsed := True;
  StopAt('before the brief one');
  Form.Poll;
  Form.Poll;
  AssertEquals('only the frames are here', 'Look', Copy(Told, 1, 4));
  Form.DebugFrame.StackSection.Collapsed := False;
  WaitForLine('Waiter');
end;

procedure TMainFormThreadTests.ADoubleClickLeavesAThreadOpen;
var
  Before: Boolean;
begin
  StopInThreads;
  AssertFalse('it chooses and does not close',
    Form.DebugFrame.StackTree.ToggleOnDblClick);
  Before := Form.DebugFrame.Stack.Lines[StackLine('System threads')].IsOpen;
  ChooseLine('System threads');
  Form.Poll;
  AssertTrue('a group opens by it', Before <>
    Form.DebugFrame.Stack.Lines[StackLine('System threads')].IsOpen);
end;

procedure TMainFormThreadTests.WhatRunsGoesNowhere;
var
  Line: Integer;
  Waiter: Int64;
begin
  OpenSource('threads.lpr', 'people.pas', StringReplace(
    ReadTestFile(DebugFixturePath('threads.lpr')), 'Brief.WaitFor;',
    'Sleep(5000); Brief.WaitFor;', []));
  StopAt('before the brief one');
  WaitForLine('Waiter');
  OpenLine('Waiter');
  WaitForLine('Execute');
  Waiter := Form.DebugFrame.Stack.Lines[StackLine('Waiter')].Thread;
  Put(1);
  Line := Editor.Carets[0].PosY;
  Form.Controller.DebugContinue;
  PollFor('running', @IsRunning);
  Form.DebugFrame.OnChooseFrame(Waiter, 0);
  Form.Poll;
  AssertEquals('the caret stays', Line, Editor.Carets[0].PosY);
end;

function TMainFormThreadTests.IsRunning: Boolean;
begin
  Result := Form.Controller.DebugState = dcsRunning;
end;

initialization
  RegisterTest(TMainFormThreadTests);
end.
