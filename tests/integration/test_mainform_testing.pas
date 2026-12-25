unit test_mainform_testing;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_window_support;

type
  TMainFormTestingTests = class(TTyCommandWindowTestCase)
  private
    FWanted: string;
    function HasEnded: Boolean;
    function IsIdle: Boolean;
    function OnePassed: Boolean;
    function HasStopped: Boolean;
    function HasStoppedAgain: Boolean;
    function HasTests: Boolean;
    function IsBuilding: Boolean;
    function IsListing: Boolean;
    function IsRunning: Boolean;
    function HasWindowRunner: Boolean;
    function Shown: string;
    function ShowsWanted: Boolean;
    procedure OpenSample;
    procedure WaitForTests;
  published
    procedure TestsAreThereBeforeABuild;
    procedure RunningATestBuildsTheProgramFirst;
    procedure FailedTestsAreRunAgain;
    procedure AMessageStandsBelowItsTest;
    procedure ADoubleClickGoesToTheTest;
    procedure TheTestAtTheCursorRuns;
    procedure AChangedProgramIsAskedAgain;
    procedure ATestIsDebugged;
    procedure ADebuggedTestIsRestartedAsThatTest;
    procedure StoppingEndsTheRun;
    procedure AProgramThatDoesNotBuildSaysSo;
    procedure TheButtonsFollowTheSelection;
    procedure ATestOfAGroupIsFoundByItsClass;
    procedure TypingWhileItBuildsIsNoFailure;
    procedure StoppingTheBuildIsNoFailure;
    procedure StoppingTheListRunsNothing;
    procedure AnExchangedRunnerIsNoticed;
    procedure OtherProjectsRunThoughOneDoesNotBuild;
    procedure AProjectWithoutTestsSaysHow;
    procedure TheCommandsAreInTheMenu;
  end;

implementation

uses
  tyfpcode.app.controller, tyfpcode.app.menumodel, tyfpcode.app.testing,
  tyfpcode.build.outputchannels, tyfpcode.debug.client,
  tyfpcode.test.session,
  tyfpcode.ui.editorchange, test_support;

const
  OneMinute = 1 / 24 / 60;
  ProjectText = '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectOptions>'#10'    <Version Value="12"/>'#10 +
    '    <General>'#10'      <Flags>'#10 +
    '        <MainUnitHasCreateFormStatements Value="False"/>'#10 +
    '        <MainUnitHasTitleStatement Value="False"/>'#10 +
    '        <MainUnitHasScaledStatement Value="False"/>'#10 +
    '      </Flags>'#10'      <SessionStorage Value="None"/>'#10 +
    '    </General>'#10'    <RequiredPackages>'#10'      <Item>'#10 +
    '        <PackageName Value="FCL"/>'#10'      </Item>'#10 +
    '    </RequiredPackages>'#10'    <Units>'#10'      <Unit>'#10 +
    '        <Filename Value="sample.lpr"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10 +
    '      <Unit>'#10'        <Filename Value="sampletests.pas"/>'#10 +
    '        <IsPartOfProject Value="True"/>'#10'      </Unit>'#10 +
    '    </Units>'#10'  </ProjectOptions>'#10'  <CompilerOptions>'#10 +
    '    <Version Value="11"/>'#10'    <SearchPaths>'#10 +
    '      <UnitOutputDirectory Value="lib"/>'#10'    </SearchPaths>'#10 +
    '    <Linking>'#10'      <Debugging>'#10 +
    '        <DebugInfoType Value="dsDwarf3"/>'#10'      </Debugging>'#10 +
    '    </Linking>'#10'  </CompilerOptions>'#10'</CONFIG>'#10;

procedure TMainFormTestingTests.OpenSample;
var
  Fixtures: string;
begin
  Fixtures := TestsDirectory + 'fixtures' + PathDelim + 'testing' +
    PathDelim;
  CopyTestFile(Fixtures + 'sample.lpr', Root + 'sample.lpr');
  CopyTestFile(Fixtures + 'sampletests.pas', Root + 'sampletests.pas');
  AssertEquals('it is older than what the compiler can tell apart', 0,
    FileSetDate(Root + 'sampletests.pas', DateTimeToFileDate(
    Now - OneMinute)));
  WriteTestFile(Root + 'sample.lpi', ProjectText);
  AssertTrue('the project opens', Form.OpenDocument(Root + 'sample.lpi'));
end;

function TMainFormTestingTests.HasTests: Boolean;
begin
  Result := (Form.TestingDesk.Testing.Count > 0) and
    (Length(Form.TestingDesk.Testing[0].Session.Rows) > 0);
end;

function TMainFormTestingTests.HasEnded: Boolean;
begin
  Result := (Form.TestingDesk.Testing.State = tisIdle) and
    ((Form.TestingDesk.Testing.CountOf(tesUnknown) < 13) or
    (Form.TestingDesk.Testing.Reason <> ''));
end;

function TMainFormTestingTests.IsRunning: Boolean;
begin
  Result := Form.TestingDesk.Testing.State = tisRunning;
end;

function TMainFormTestingTests.IsBuilding: Boolean;
begin
  Result := Form.TestingDesk.Testing.State = tisBuilding;
end;

function TMainFormTestingTests.IsListing: Boolean;
begin
  Result := Form.TestingDesk.Testing.State = tisListing;
end;

function TMainFormTestingTests.HasWindowRunner: Boolean;
begin
  Result := Form.TestingDesk.Testing.HasWindowRunner;
end;

function TMainFormTestingTests.HasStoppedAgain: Boolean;
begin
  Result := HasStopped and
    (IntToStr(Form.Controller.DebugStop.ThreadId) <> FWanted);
end;

function TMainFormTestingTests.HasStopped: Boolean;
begin
  Result := (Form.Controller.DebugState = dcsStopped) and
    (Form.Controller.DebugStop.Line > 0);
end;

function TMainFormTestingTests.Shown: string;
const
  Marks: array[TTyTestState] of string = ('', ' waits', ' runs', ' passed',
    ' failed', ' error', ' ignored', ' not run');
var
  Row: TTyTestRow;
begin
  Result := '';
  for Row in Form.TestingDesk.Testing[0].Session.Rows do
    if Row.State <> tesUnknown then
      Result := Result + Row.Name + Marks[Row.State] + '|';
end;

function TMainFormTestingTests.ShowsWanted: Boolean;
begin
  Result := (Form.TestingDesk.Testing.State = tisIdle) and
    (Shown = FWanted);
end;

procedure TMainFormTestingTests.WaitForTests;
begin
  PollFor('finding the tests', @HasTests);
end;

procedure TMainFormTestingTests.TestsAreThereBeforeABuild;
begin
  OpenSample;
  WaitForTests;
  Form.Poll;
  AssertFalse('nothing was built', FileExists(Root + 'sample.exe'));
  AssertEquals(13, Length(Form.TestingDesk.Testing[0].Session.Rows));
  AssertEquals('13 tests', Form.TestingFrame.SummaryLabel.Caption);
  AssertEquals('project, suites and tests', 19,
    Form.TestingFrame.Surface.Count);
  AssertEquals('sample  (13)', Form.TestingFrame.Surface.TextOf(0));
  AssertEquals('TGoodTests  (3)', Form.TestingFrame.Surface.TextOf(1));
end;

procedure TMainFormTestingTests.RunningATestBuildsTheProgramFirst;
begin
  OpenSample;
  WaitForTests;
  Form.TestingFrame.ChooseTest('TBadTests.Fails');
  Form.TestingFrame.RunChosenButton.OnClick(nil);
  Form.Poll;
  AssertTrue('it builds', Form.TestingDesk.Testing.State = tisBuilding);
  FWanted := 'Fails failed|';
  PollFor('running the test', @ShowsWanted);
  AssertEquals('1 failed', Form.TestingFrame.SummaryLabel.Caption);
  AssertEquals('its suite shows it too', 'circle-x',
    Form.TestingFrame.Surface.IconOf(5));
  FWanted := 'Adds passed|Subtracts passed|Waits passed|Fails failed|' +
    'Raises error|IsLeftOut ignored|Passes passed|';
  Form.TestingDesk.Testing.RunTests(Root + 'sample.lpi', ['TGoodTests',
    'TBadTests']);
  PollFor('running two suites', @ShowsWanted);
  AssertEquals('4 passed, 2 failed, 1 left out',
    Form.TestingFrame.SummaryLabel.Caption);
  ShowWindow(1200, 900);
  Run('workbench.testing');
  Form.TestingFrame.ChooseTest('TBadTests.Fails');
  Picture('testing');
end;

procedure TMainFormTestingTests.FailedTestsAreRunAgain;
begin
  OpenSample;
  WaitForTests;
  AssertEquals('No test failed.', Command('workbench.test.failed').Reason);
  Form.TestingDesk.Testing.RunTests(Root + 'sample.lpi', ['TBadTests']);
  FWanted := 'Fails failed|Raises error|IsLeftOut ignored|Passes passed|';
  PollFor('running the suite', @ShowsWanted);
  Run('workbench.test.failed');
  Form.Poll;
  AssertEquals('only those', 2, Length(
    Form.TestingDesk.Testing[0].Session.Planned));
  PollFor('running them again', @ShowsWanted);
end;

procedure TMainFormTestingTests.AMessageStandsBelowItsTest;
begin
  OpenSample;
  WaitForTests;
  Form.TestingDesk.Testing.RunTests(Root + 'sample.lpi', ['TBadTests']);
  PollFor('running the suite', @HasEnded);
  Form.Poll;
  Form.TestingFrame.ChooseTest('TBadTests.Fails');
  AssertEquals('"the sum <of> two" expected: <5> but was: <4>',
    Trim(Form.TestingFrame.DetailEdit.Text));
  Form.TestingFrame.ChooseTest('TBadTests.Raises');
  AssertEquals('EConvertError: not a number',
    Trim(Form.TestingFrame.DetailEdit.Text));
  Form.TestingFrame.ChooseTest('TBadTests.Passes');
  AssertEquals('', Trim(Form.TestingFrame.DetailEdit.Text));
end;

procedure TMainFormTestingTests.ADoubleClickGoesToTheTest;
begin
  OpenSample;
  WaitForTests;
  Form.TestingFrame.ChooseTest('TBadTests.Raises');
  Form.TestingFrame.TestsTree.OnDblClick(Form.TestingFrame.TestsTree);
  AssertTrue('its unit opens', SameFileName(Root + 'sampletests.pas',
    Form.Controller.Document.Path));
  AssertEquals('at its body', 'procedure TBadTests.Raises;',
    UTF8Encode(Editor.Strings.Lines[Editor.Carets[0].PosY]));
end;

procedure TMainFormTestingTests.TheTestAtTheCursorRuns;
begin
  OpenSample;
  WaitForTests;
  AssertTrue(Form.OpenDocument(Root + 'sampletests.pas'));
  Put(1);
  AssertEquals('The cursor is not in a test.',
    Command('workbench.test.atcursor').Reason);
  Form.TestingFrame.ChooseTest('TGoodTests.Subtracts');
  Form.TestingFrame.GoToItem.OnClick(nil);
  Put(Editor.Carets[0].PosY + 3);
  Press(120, [ssAlt]);
  FWanted := 'Subtracts passed|';
  PollFor('running it', @ShowsWanted);
  while Pos('THelper.IsNoTest', UTF8Encode(Editor.Strings.Lines[
    Editor.Carets[0].PosY])) = 0 do
    Put(Editor.Carets[0].PosY + 2);
  AssertEquals('a routine that is no test, below the last one',
    'The cursor is not in a test.',
    Command('workbench.test.atcursor').Reason);
end;

procedure TMainFormTestingTests.AChangedProgramIsAskedAgain;
var
  Text: string;
begin
  OpenSample;
  WaitForTests;
  Form.TestingDesk.Testing.RunTests(Root + 'sample.lpi',
    ['TGoodTests.Adds']);
  FWanted := 'Adds passed|';
  PollFor('running a test', @ShowsWanted);
  Text := ReadTestFile(Root + 'sampletests.pas');
  Text := StringReplace(Text, '    procedure Adds;',
    '    procedure Adds;'#10'    procedure AddsMore;', []);
  Text := StringReplace(Text, 'procedure TGoodTests.Subtracts;',
    'procedure TGoodTests.AddsMore;'#10'begin'#10'end;'#10#10 +
    'procedure TGoodTests.Subtracts;', []);
  WriteTestFile(Root + 'sampletests.pas', Text);
  Form.TestingDesk.Testing.RunTests(Root + 'sample.lpi', ['TGoodTests']);
  FWanted := 'Adds passed|AddsMore passed|Subtracts passed|Waits passed|';
  PollFor('running the changed program', @ShowsWanted);
end;

procedure TMainFormTestingTests.ATestIsDebugged;
var
  Line: Integer;
begin
  OpenSample;
  WaitForTests;
  Form.TestingFrame.ChooseTest('TGoodTests.Adds');
  Form.TestingFrame.GoToItem.OnClick(nil);
  Line := Editor.Carets[0].PosY + 3;
  Form.Controller.ToggleBreakpoint(Root + 'sampletests.pas', Line);
  Form.TestingFrame.DebugButton.OnClick(nil);
  PollFor('stopping in the test', @HasStopped);
  AssertEquals(Line, Form.Controller.DebugStop.Line);
  Form.Controller.StopDebugging;
end;

procedure TMainFormTestingTests.ADebuggedTestIsRestartedAsThatTest;
var
  Line: Integer;
  Thread: Int64;
begin
  OpenSample;
  WaitForTests;
  Form.TestingFrame.ChooseTest('TGoodTests.Adds');
  Form.TestingFrame.GoToItem.OnClick(nil);
  Line := Editor.Carets[0].PosY + 3;
  Form.Controller.ToggleBreakpoint(Root + 'sampletests.pas', Line);
  Form.TestingFrame.DebugButton.OnClick(nil);
  PollFor('stopping in the test', @HasStopped);
  Thread := Form.Controller.DebugStop.ThreadId;
  FWanted := IntToStr(Thread);
  Run('workbench.debug.restart');
  PollFor('stopping again', @HasStoppedAgain);
  AssertEquals(Line, Form.Controller.DebugStop.Line);
  AssertTrue('only that test runs', Pos('--suite=TGoodTests.Adds',
    Form.Controller.OutputChannels.View(tocRun).RowText(0)) > 0);
  Form.Controller.StopDebugging;
end;

procedure TMainFormTestingTests.StoppingEndsTheRun;
begin
  OpenSample;
  WaitForTests;
  Form.TestingDesk.Testing.RunTests(Root + 'sample.lpi', ['TSlowTests']);
  PollFor('the run', @IsRunning);
  Run('workbench.test.stop');
  FWanted := 'Sleeps not run|';
  PollFor('the stop', @ShowsWanted);
  AssertEquals('1 not run', Form.TestingFrame.SummaryLabel.Caption);
end;

procedure TMainFormTestingTests.AProgramThatDoesNotBuildSaysSo;
begin
  OpenSample;
  WaitForTests;
  WriteTestFile(Root + 'sampletests.pas', 'unit sampletests; nonsense');
  Run('workbench.test.all');
  PollFor('the failed build', @HasEnded);
  Form.Poll;
  AssertEquals(TestingBuildFailed, Form.TestingDesk.Testing.Reason);
  AssertEquals('it stands in the window', TestingBuildFailed,
    Trim(Form.TestingFrame.DetailEdit.Text));
end;

procedure TMainFormTestingTests.TheButtonsFollowTheSelection;
begin
  OpenSample;
  WaitForTests;
  Form.Poll;
  AssertFalse('nothing is chosen',
    Form.TestingFrame.RunChosenButton.Enabled);
  Form.TestingFrame.ChooseTest('TGoodTests.Adds');
  Form.Poll;
  AssertTrue('the chosen one can be run',
    Form.TestingFrame.RunChosenButton.Enabled);
  AssertTrue('and debugged', Form.TestingFrame.DebugButton.Enabled);
end;

procedure TMainFormTestingTests.ATestOfAGroupIsFoundByItsClass;
var
  Line: Integer;
begin
  OpenSample;
  WaitForTests;
  Form.TestingFrame.ChooseTest('TSlowTests.Sleeps');
  Form.TestingFrame.GoToItem.OnClick(nil);
  Line := Editor.Carets[0].PosY + 3;
  Form.Controller.ToggleBreakpoint(Root + 'sampletests.pas', Line);
  Put(Line);
  Run('workbench.test.debug');
  PollFor('stopping in the test', @HasStopped);
  AssertEquals(Line, Form.Controller.DebugStop.Line);
  Form.Controller.StopDebugging;
  AssertEquals('it stands in its group', 'Slow.TSlowTests',
    Form.TestingDesk.Testing[0].Session.Rows[12].Suite);
  Form.TestingFrame.ChooseTest('TSlowTests.Sleeps');
  AssertTrue('and is chosen there', Command(
    'workbench.test.selected').Enabled);
end;

procedure TMainFormTestingTests.TypingWhileItBuildsIsNoFailure;
begin
  OpenSample;
  WaitForTests;
  AssertTrue(Form.OpenDocument(Root + 'sampletests.pas'));
  Form.TestingDesk.Testing.RunTests(Root + 'sample.lpi',
    ['TGoodTests.Adds']);
  PollFor('the build', @IsBuilding);
  Put(1);
  Editor.TextInsertAtCarets('{later}'#10, False, False, False);
  PollFor('the end', @HasEnded);
  AssertEquals('the program was built', '',
    Form.TestingDesk.Testing.Reason);
  AssertEquals('Adds passed|', Shown);
end;

procedure TMainFormTestingTests.StoppingTheBuildIsNoFailure;
begin
  OpenSample;
  WaitForTests;
  Run('workbench.test.all');
  PollFor('the build', @IsBuilding);
  Run('workbench.test.stop');
  PollFor('the end', @IsIdle);
  AssertEquals('it was wanted', '', Form.TestingDesk.Testing.Reason);
  AssertEquals('and nothing ran', '', Shown);
end;

procedure TMainFormTestingTests.StoppingTheListRunsNothing;
begin
  OpenSample;
  WaitForTests;
  Run('workbench.test.all');
  PollFor('the list', @IsListing);
  Run('workbench.test.stop');
  PollFor('the end', @IsIdle);
  AssertEquals('it was wanted', '', Form.TestingDesk.Testing.Reason);
  AssertEquals('and nothing ran', '', Shown);
end;

function TMainFormTestingTests.IsIdle: Boolean;
begin
  Result := Form.TestingDesk.Testing.State = tisIdle;
end;

procedure TMainFormTestingTests.AnExchangedRunnerIsNoticed;
begin
  OpenSample;
  WaitForTests;
  AssertTrue(Form.OpenDocument(Root + 'sample.lpr'));
  TakeEditorText(Editor, UTF8Decode(StringReplace(EditorText,
    'consoletestrunner', 'guitestrunner', [])));
  Run('workbench.save');
  PollFor('looking again', @HasWindowRunner);
end;

procedure TMainFormTestingTests.OtherProjectsRunThoughOneDoesNotBuild;
const
  GroupText = '<?xml version="1.0" encoding="UTF-8"?>'#10'<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="2">'#10'    <Targets>'#10 +
    '      <Target FileName="bad/sample.lpi"/>'#10 +
    '      <Target FileName="sample.lpi"/>'#10'    </Targets>'#10 +
    '  </ProjectGroup>'#10'</CONFIG>'#10;
var
  Fixtures: string;
begin
  Fixtures := TestsDirectory + 'fixtures' + PathDelim + 'testing' +
    PathDelim;
  ForceDirectories(Root + 'bad');
  CopyTestFile(Fixtures + 'sample.lpr', Root + 'sample.lpr');
  CopyTestFile(Fixtures + 'sample.lpr', Root + 'bad/sample.lpr');
  CopyTestFile(Fixtures + 'sampletests.pas', Root + 'sampletests.pas');
  WriteTestFile(Root + 'bad/sampletests.pas', 'unit sampletests; nonsense');
  WriteTestFile(Root + 'sample.lpi', ProjectText);
  WriteTestFile(Root + 'bad/sample.lpi', ProjectText);
  WriteTestFile(Root + 'both.lpg', GroupText);
  AssertTrue('the group opens', Form.OpenDocument(Root + 'both.lpg'));
  Form.Poll;
  AssertEquals('both have tests', 2, Form.TestingDesk.Testing.Count);
  Form.TestingDesk.Testing.RunTests(Root + 'bad' + PathDelim +
    'sample.lpi', nil);
  Form.TestingDesk.Testing.RunTests(Root + 'sample.lpi',
    ['TGoodTests.Adds']);
  PollFor('the second one runs', @OnePassed);
  PollFor('the end', @IsIdle);
  AssertEquals('what failed is still told', TestingBuildFailed,
    Form.TestingDesk.Testing.Reason);
end;

function TMainFormTestingTests.OnePassed: Boolean;
begin
  Result := Form.TestingDesk.Testing.CountOf(tesPassed) = 1;
end;

procedure TMainFormTestingTests.AProjectWithoutTestsSaysHow;
begin
  OpenSample;
  Run('workbench.closeproject');
  WriteTestFile(Root + 'sample.lpr', 'program sample;'#10 +
    'uses GuiTestRunner;'#10'begin'#10'end.'#10);
  AssertTrue(Form.OpenDocument(Root + 'sample.lpi'));
  Form.Poll;
  AssertTrue('there is nothing to choose',
    Form.TestingFrame.NoTests.Visible);
  ShowWindow(1200, 900);
  Editor.SetFocus;
  Run('workbench.testing');
  AssertTrue('the window takes the keyboard all the same',
    Form.TestingFrame.ContainsControl(Form.ActiveControl));
  AssertTrue(Form.TestingFrame.NoTests.Description,
    Pos('guitestrunner', Form.TestingFrame.NoTests.Description) > 0);
  AssertEquals('No open project has tests that can be run here.',
    Command('workbench.test.all').Reason);
end;

procedure TMainFormTestingTests.TheCommandsAreInTheMenu;
var
  Id: string;
  Item: TTyMenuEntry;
  Text: string;
begin
  Text := '';
  for Item in WorkbenchMenu do
    Text := Text + Item.Id + '|';
  for Id in TStringArray.Create('workbench.testing', 'workbench.test.all',
    'workbench.test.atcursor', 'workbench.test.debug',
    'workbench.test.stop') do
    AssertTrue(Id, Pos(Id + '|', Text) > 0);
end;

initialization
  RegisterTest(TMainFormTestingTests);
end.
