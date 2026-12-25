unit test_mainform_search;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LCLType, fpcunit, testregistry, tyControls.TreeView,
  tyfpcode.ui.findbar, tyfpcode.ui.searchframe, test_window_support;

type
  TMainFormSearchTests = class(TTyCommandWindowTestCase)
  private
    function Answered: Boolean;
    function OneIsFound: Boolean;
    function Bar: TTyFindBarFrame;
    function Hits: string;
    function View: TTySearchFrame;
    function OnDisk(const AName: string): string;
    procedure Enter(AControl: TObject);
    procedure LeaveOut(const AText: string);
    procedure LookFor(const ANeedle: string);
    procedure OpenProject;
  published
    procedure ThePatternButtonFindsByPattern;
    procedure AWrongPatternIsToldInTheBar;
    procedure ReplacingAPatternFillsItsGroups;
    procedure AReplacementMayBreakTheLine;
    procedure APatternThatNeverEndsLeavesTheWindowAlive;
    procedure TheSearchViewFindsByPatternAndMask;
    procedure ReplacingInFilesChangesOpenAndClosedOnes;
    procedure AHitWithoutItsMarkStays;
    procedure UndoPutsTheFilesBack;
    procedure NothingIsReplacedWhileTheSearchRuns;
    procedure AReplacementTypedMeanwhileIsUsed;
    procedure UndoStaysWhenTheListIsCut;
    procedure WhatWasLeftOutStaysLeftOut;
    procedure AProblemOfThePatternIsShown;
  end;

implementation

uses
  tyfpcode.core.workspacesearch, tyfpcode.create.builtin,
  test_project_support, test_support;

type
  TTyTreeAccess = class(TTyTreeView);

function TMainFormSearchTests.Bar: TTyFindBarFrame;
begin
  Result := Form.FindBar;
end;

function TMainFormSearchTests.View: TTySearchFrame;
begin
  Result := Form.FindComponent('SearchFrame') as TTySearchFrame;
end;

function TMainFormSearchTests.Answered: Boolean;
begin
  Result := not Form.Controller.SearchPending;
end;

procedure TMainFormSearchTests.Enter(AControl: TObject);
var
  Pressed: Word;
begin
  Pressed := VK_RETURN;
  if AControl = View.ReplaceEdit then
    View.ReplaceEdit.OnKeyDown(AControl, Pressed, [])
  else if AControl = View.MasksEdit then
    View.MasksEdit.OnKeyDown(AControl, Pressed, [])
  else
    View.QueryEdit.OnKeyDown(View.QueryEdit, Pressed, []);
  AssertEquals('Enter is taken', 0, Pressed);
  PollFor('the search answers', @Answered);
  Form.Poll;
end;

procedure TMainFormSearchTests.LookFor(const ANeedle: string);
begin
  View.QueryEdit.Text := ANeedle;
  Enter(View.QueryEdit);
end;

function TMainFormSearchTests.Hits: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to View.ResultsTree.Items.Count - 1 do
    Result := Result + Copy(View.ResultsTree.Items[Index].Text, 1, 40) + '|';
end;

function TMainFormSearchTests.OnDisk(const AName: string): string;
begin
  Result := ReadTestFile(Root + 'Tool' + PathDelim + AName);
end;

procedure TMainFormSearchTests.OpenProject;
begin
  CreateTemplateProject(BuiltinConsoleId, 'Tool', Root + 'Tool');
  MakeFile('Tool/one.pas', 'unit one;'#13#10'// alpha1 alpha2'#13#10'end.');
  MakeFile('Tool/two.pas', 'unit two;'#10'// alpha3 '#$C3#$A9#10'end.');
  AssertTrue('the project opens',
    Form.OpenDocument(Root + 'Tool' + PathDelim + 'Tool.lpi'));
  AssertTrue('the first unit opens',
    Form.OpenDocument(Root + 'Tool' + PathDelim + 'one.pas'));
  Run('workbench.addfile');
  AssertTrue('the second unit opens',
    Form.OpenDocument(Root + 'Tool' + PathDelim + 'two.pas'));
  Run('workbench.addfile');
  Run('workbench.close');
  Form.Poll;
end;

procedure TMainFormSearchTests.ThePatternButtonFindsByPattern;
begin
  Open('a.pas', 'a1 b2'#10'c3 a.'#10);
  Run('workbench.find');
  Bar.FindEdit.Text := '[ab]\d';
  Form.Poll;
  AssertEquals('as text it is not there', 'No results',
    Bar.CountLabel.Caption);
  Bar.PatternButton.Down := True;
  Bar.PatternButton.OnClick(Bar.PatternButton);
  Form.Poll;
  AssertEquals('as a pattern it is', '2 found', Bar.CountLabel.Caption);
  Bar.Step(True);
  Bar.Step(True);
  AssertEquals('the second is selected', 'b2',
    UTF8Encode(Editor.TextSelected));
end;

procedure TMainFormSearchTests.AWrongPatternIsToldInTheBar;
begin
  Open('a.pas', 'a1'#10);
  Run('workbench.find');
  Bar.PatternButton.Down := True;
  Bar.FindEdit.Text := '(a';
  Form.Poll;
  AssertTrue('the reason is shown: ' + Bar.CountLabel.Caption,
    (Bar.CountLabel.Caption <> '') and
    (Bar.CountLabel.Caption <> 'No results'));
  Bar.FindEdit.Text := '(a)';
  Form.Poll;
  AssertEquals('and goes', '1 found', Bar.CountLabel.Caption);
end;

procedure TMainFormSearchTests.ReplacingAPatternFillsItsGroups;
begin
  ShowWindow;
  Open('a.pas', 'x := y;'#10'a := b;'#10);
  Run('workbench.replace');
  Bar.PatternButton.Down := True;
  Bar.FindEdit.Text := '(\w) := (\w)';
  Bar.ReplaceEdit.Text := '$2 := $1';
  Picture('findbar');
  Bar.ReplaceAll;
  Form.Poll;
  AssertEquals('both are swapped', 'y := x;'#10'b := a;'#10, EditorText);
  Form.ActiveControl := Editor;
  Run('editor.undo');
  Form.Poll;
  AssertEquals('one step takes both back', 'x := y;'#10'a := b;'#10,
    EditorText);
end;

procedure TMainFormSearchTests.AReplacementMayBreakTheLine;
begin
  Open('a.pas', 'a, b, c'#10);
  Run('workbench.replace');
  Bar.PatternButton.Down := True;
  Bar.FindEdit.Text := ', ';
  Bar.ReplaceEdit.Text := ',\n';
  Bar.ReplaceAll;
  Form.Poll;
  AssertEquals('each stands in its line', 'a,'#10'b,'#10'c'#10, EditorText);
end;

procedure TMainFormSearchTests.APatternThatNeverEndsLeavesTheWindowAlive;
var
  Since: QWord;
begin
  Open('a.pas', StringOfChar('a', 60) + 'b'#10);
  Run('workbench.find');
  Bar.PatternButton.Down := True;
  Since := GetTickCount64;
  Bar.FindEdit.Text := '(a+)+(a+)+(a+)+c';
  Form.Poll;
  AssertTrue('the window comes back', GetTickCount64 - Since < 2000);
  Since := GetTickCount64;
  Bar.FindEdit.Text := '(a+)+(a+)+(a+)+d';
  Form.Poll;
  AssertTrue('a slow one does not hold up each key',
    GetTickCount64 - Since < FindWaitMs);
  Bar.FindEdit.Text := 'b';
  PollFor('the next one is answered', @OneIsFound);
end;

function TMainFormSearchTests.OneIsFound: Boolean;
begin
  Result := Bar.CountLabel.Caption = '1 found';
end;

procedure TMainFormSearchTests.TheSearchViewFindsByPatternAndMask;
begin
  OpenProject;
  View.PatternButton.Down := True;
  LookFor('alpha\d');
  AssertTrue('three hits: ' + Hits, (Pos('one.pas', Hits) > 0) and
    (Pos('two.pas', Hits) > 0));
  View.MasksEdit.Text := '-two*';
  Enter(View.MasksEdit);
  AssertTrue('one file is left: ' + Hits, (Pos('one.pas', Hits) > 0) and
    (Pos('two.pas', Hits) = 0));
end;

procedure TMainFormSearchTests.ReplacingInFilesChangesOpenAndClosedOnes;
begin
  OpenProject;
  Run('workbench.replaceinfiles');
  AssertTrue('the field is shown', View.ReplacePanel.Visible);
  View.PatternButton.Down := True;
  View.ReplaceEdit.Text := 'beta$1';
  LookFor('alpha(\d)');
  AssertTrue('a hit says what it becomes: ' + Hits,
    Pos('2: // [alpha1 > beta1] alpha2', Hits) > 0);
  AssertEquals('the button counts', 'Replace 3', View.ReplaceButton.Caption);
  View.ReplaceButton.OnClick(View.ReplaceButton);
  Form.Poll;
  AssertEquals('it is told', 'Replaced 3 in 2 files.',
    View.OutcomeLabel.Caption);
  AssertEquals('the open file is changed in the editor',
    'unit one;'#10'// beta1 beta2'#10'end.', EditorText);
  AssertTrue('and not saved yet', Form.Controller.Document.Modified);
  AssertEquals('the closed one on disk', 'unit two;'#10'// beta3 '#$C3#$A9 +
    #10'end.', OnDisk('two.pas'));
end;

procedure TMainFormSearchTests.LeaveOut(const AText: string);
var
  Index: Integer;
  Pressed: Word;
begin
  for Index := 0 to View.ResultsTree.Items.Count - 1 do
    if Pos(AText, View.ResultsTree.Items[Index].Text) > 0 then
    begin
      View.ResultsTree.Selected := View.ResultsTree.Items[Index].Node;
      Pressed := VK_SPACE;
      TTyTreeAccess(View.ResultsTree).KeyDown(Pressed, []);
      Exit;
    end;
  Fail('there is no row with ' + AText + ': ' + Hits);
end;

procedure TMainFormSearchTests.AHitWithoutItsMarkStays;
begin
  ShowWindow;
  OpenProject;
  Run('workbench.replaceinfiles');
  View.ReplaceEdit.Text := 'beta';
  LookFor('alpha');
  AssertEquals('all are marked', 'Replace 3', View.ReplaceButton.Caption);
  LeaveOut('alpha1 [');
  AssertEquals('one mark is gone', 'Replace 2', View.ReplaceButton.Caption);
  Picture('replace');
  View.ReplaceEdit.Text := 'gamma';
  Enter(View.ReplaceEdit);
  AssertEquals('it stays gone', 'Replace 2', View.ReplaceButton.Caption);
end;

procedure TMainFormSearchTests.UndoPutsTheFilesBack;
begin
  OpenProject;
  Run('workbench.replaceinfiles');
  View.ReplaceEdit.Text := 'beta';
  LookFor('alpha');
  View.ReplaceButton.OnClick(View.ReplaceButton);
  Form.Poll;
  AssertTrue('undo is offered', View.UndoLink.Visible);
  View.UndoLink.OnClick(View.UndoLink);
  PollFor('the search answers', @Answered);
  AssertEquals('the open file', 'unit one;'#10'// alpha1 alpha2'#10'end.',
    EditorText);
  AssertEquals('the closed file', 'unit two;'#10'// alpha3 '#$C3#$A9 +
    #10'end.', OnDisk('two.pas'));
  AssertFalse('there is no second undo', Form.Controller.CanUndoReplace);
end;

procedure TMainFormSearchTests.NothingIsReplacedWhileTheSearchRuns;
begin
  OpenProject;
  Run('workbench.replaceinfiles');
  View.ReplaceEdit.Text := 'old';
  LookFor('alpha');
  AssertTrue('the button is ready', View.ReplaceButton.Enabled);
  View.ReplaceEdit.Text := 'new';
  AssertFalse('not until the hits say new', View.ReplaceButton.Enabled);
  View.ReplaceButton.OnClick(View.ReplaceButton);
  AssertEquals('nothing is replaced with the old text',
    'unit one;'#10'// alpha1 alpha2'#10'end.', EditorText);
  PollFor('the search answers', @Answered);
  AssertTrue('now it is', View.ReplaceButton.Enabled);
  View.ReplaceButton.OnClick(View.ReplaceButton);
  AssertEquals('with the new one', 'unit one;'#10'// new1 new2'#10'end.',
    EditorText);
end;

procedure TMainFormSearchTests.AReplacementTypedMeanwhileIsUsed;
var
  Pressed: Word;
begin
  OpenProject;
  Run('workbench.replaceinfiles');
  View.QueryEdit.Text := 'alpha';
  Pressed := VK_RETURN;
  View.QueryEdit.OnKeyDown(View.QueryEdit, Pressed, []);
  View.ReplaceEdit.Text := 'late';
  PollFor('the search answers', @Answered);
  Form.Poll;
  View.ReplaceButton.OnClick(View.ReplaceButton);
  AssertEquals('the text in the field counts',
    'unit one;'#10'// late1 late2'#10'end.', EditorText);
end;

procedure TMainFormSearchTests.UndoStaysWhenTheListIsCut;
var
  Report: TTyWorkspaceSearchReport;
begin
  Report := Default(TTyWorkspaceSearchReport);
  Report.Cut := True;
  View.ShowOutcome('Replaced 3 in 2 files.', True);
  View.ShowReport(Report, 'alpha');
  AssertTrue('undo is still offered', View.UndoLink.Visible);
  AssertTrue('what was done is still told: ' + View.OutcomeLabel.Caption,
    Pos('Replaced 3', View.OutcomeLabel.Caption) = 1);
  AssertTrue('and that the list is cut', Pos('Only the first',
    View.OutcomeLabel.Caption) > 0);
end;

procedure TMainFormSearchTests.WhatWasLeftOutStaysLeftOut;
begin
  ShowWindow;
  OpenProject;
  Run('workbench.replaceinfiles');
  View.ReplaceEdit.Text := 'something';
  LookFor('alpha');
  LeaveOut('alpha1 [');
  AssertEquals('Replace 2', View.ReplaceButton.Caption);
  View.ReplaceButton.OnClick(View.ReplaceButton);
  PollFor('the search answers', @Answered);
  Form.Poll;
  AssertEquals('the line moved its hit',
    'unit one;'#10'// something1 alpha2'#10'end.', EditorText);
  AssertFalse('it is not chosen again', View.ReplaceButton.Enabled);
end;

procedure TMainFormSearchTests.AProblemOfThePatternIsShown;
begin
  OpenProject;
  View.PatternButton.Down := True;
  LookFor('(alpha');
  AssertTrue('the strip is shown', View.OutcomePanel.Visible);
  AssertTrue('with the reason', View.OutcomeLabel.Caption <> '');
  LookFor('alpha');
  AssertFalse('and goes', View.OutcomePanel.Visible);
end;

initialization
  RegisterTest(TMainFormSearchTests);
end.
