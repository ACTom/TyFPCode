unit test_layout;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.ui.layout;

type
  TLayoutModelTests = class(TTestCase)
  published
    procedure SelectingAPageMakesItTheOnlyActivePage;
    procedure ProblemsPageIsKnownAndSelectable;
    procedure UnknownPageIdsFallBackToOutput;
    procedure CollapseKeepsTheSelection;
    procedure SettingsRoundTripPreservesAllFourFields;
  end;

implementation

procedure TLayoutModelTests.SelectingAPageMakesItTheOnlyActivePage;
var
  Model: TTyLayoutModel;
begin
  Model := TTyLayoutModel.Create;
  try
    AssertEquals('a fresh model starts on output', LayoutPageOutput,
      Model.ActivePage);
    Model.SelectPage(LayoutPageTerminal);
    AssertEquals('selecting terminal makes it active', LayoutPageTerminal,
      Model.ActivePage);
    Model.SelectPage(LayoutPageTasks);
    AssertEquals('selecting tasks replaces terminal', LayoutPageTasks,
      Model.ActivePage);
    AssertTrue('output is known', TTyLayoutModel.IsKnownPage(LayoutPageOutput));
    AssertTrue('terminal is known',
      TTyLayoutModel.IsKnownPage(LayoutPageTerminal));
    AssertTrue('tasks is known', TTyLayoutModel.IsKnownPage(LayoutPageTasks));
    AssertFalse('sourcecontrol is a side window, not a panel page',
      TTyLayoutModel.IsKnownPage('sourcecontrol'));
    AssertFalse('merge is a tab, not a panel page',
      TTyLayoutModel.IsKnownPage('merge'));
    AssertFalse('deploy is a flow tab, not a panel page',
      TTyLayoutModel.IsKnownPage('deploy'));
    AssertFalse('templates are a flow tab, not a panel page',
      TTyLayoutModel.IsKnownPage('template'));
    AssertFalse('help has no panel page',
      TTyLayoutModel.IsKnownPage('help'));
    AssertFalse('the explorer is a tab, not a panel page',
      TTyLayoutModel.IsKnownPage('explorer'));
    AssertFalse('fpdoc has no panel page',
      TTyLayoutModel.IsKnownPage('fpdoc'));
  finally
    Model.Free;
  end;
end;

procedure TLayoutModelTests.ProblemsPageIsKnownAndSelectable;
var
  Model: TTyLayoutModel;
begin
  Model := TTyLayoutModel.Create;
  try
    AssertTrue('problems is known',
      TTyLayoutModel.IsKnownPage(LayoutPageProblems));
    Model.SelectPage(LayoutPageProblems);
    AssertEquals('selecting problems makes it active', LayoutPageProblems,
      Model.ActivePage);
  finally
    Model.Free;
  end;
end;

procedure TLayoutModelTests.UnknownPageIdsFallBackToOutput;
var
  Model: TTyLayoutModel;
begin
  Model := TTyLayoutModel.Create;
  try
    Model.SelectPage(LayoutPageTerminal);
    Model.SelectPage('no-such-page');
    AssertEquals('an unknown id falls back to output', LayoutPageOutput,
      Model.ActivePage);
    Model.SelectPage(LayoutPageTerminal);
    Model.SelectPage('');
    AssertEquals('an empty id falls back to output', LayoutPageOutput,
      Model.ActivePage);
    AssertFalse('an unknown id is not known',
      TTyLayoutModel.IsKnownPage('no-such-page'));
  finally
    Model.Free;
  end;
end;

procedure TLayoutModelTests.CollapseKeepsTheSelection;
var
  Model: TTyLayoutModel;
begin
  Model := TTyLayoutModel.Create;
  try
    Model.SelectPage(LayoutPageTerminal);
    Model.ToggleBottom;
    AssertTrue('toggling collapses the shelf', Model.BottomCollapsed);
    AssertEquals('collapsing keeps the selection', LayoutPageTerminal,
      Model.ActivePage);
    Model.ToggleBottom;
    AssertFalse('toggling again restores the shelf', Model.BottomCollapsed);
    AssertEquals('restoring keeps the selection', LayoutPageTerminal,
      Model.ActivePage);
    Model.SetLeftCollapsed(True);
    Model.SetRightCollapsed(True);
    AssertTrue('the left sidebar collapses', Model.LeftCollapsed);
    AssertTrue('the right sidebar collapses', Model.RightCollapsed);
    AssertEquals('sidebar collapse keeps the selection', LayoutPageTerminal,
      Model.ActivePage);
    Model.SetLeftCollapsed(False);
    Model.SetRightCollapsed(False);
    AssertFalse('the left sidebar restores', Model.LeftCollapsed);
    AssertFalse('the right sidebar restores', Model.RightCollapsed);
    AssertEquals('sidebar restore keeps the selection', LayoutPageTerminal,
      Model.ActivePage);
  finally
    Model.Free;
  end;
end;

procedure TLayoutModelTests.SettingsRoundTripPreservesAllFourFields;
var
  Entries: TStringList;
  Loaded: TTyLayoutModel;
  Model: TTyLayoutModel;
begin
  AssertEquals('the bottom page key is stable', 'layout.bottom-page',
    LayoutBottomPageKey);
  AssertEquals('the bottom collapsed key is stable', 'layout.bottom-collapsed',
    LayoutBottomCollapsedKey);
  AssertEquals('the left collapsed key is stable', 'layout.left-collapsed',
    LayoutLeftCollapsedKey);
  AssertEquals('the right collapsed key is stable', 'layout.right-collapsed',
    LayoutRightCollapsedKey);
  Entries := TStringList.Create;
  try
    Model := TTyLayoutModel.Create;
    try
      Model.SelectPage(LayoutPageTasks);
      Model.ToggleBottom;
      Model.SetLeftCollapsed(True);
      Model.SetRightCollapsed(True);
      Model.ApplyToSettings(Entries);
    finally
      Model.Free;
    end;
    Loaded := TTyLayoutModel.Create;
    try
      Loaded.LoadFromSettings(Entries);
      AssertEquals('the page survives a settings round trip', LayoutPageTasks,
        Loaded.ActivePage);
      AssertTrue('bottom collapsed survives', Loaded.BottomCollapsed);
      AssertTrue('left collapsed survives', Loaded.LeftCollapsed);
      AssertTrue('right collapsed survives', Loaded.RightCollapsed);
    finally
      Loaded.Free;
    end;
    Entries.Values[LayoutBottomPageKey] := 'no-such-page';
    Entries.Values[LayoutBottomCollapsedKey] := 'maybe';
    Loaded := TTyLayoutModel.Create;
    try
      Loaded.LoadFromSettings(Entries);
      AssertEquals('an unknown stored page falls back to output',
        LayoutPageOutput, Loaded.ActivePage);
      AssertFalse('a corrupt boolean reads as visible',
        Loaded.BottomCollapsed);
    finally
      Loaded.Free;
    end;
  finally
    Entries.Free;
  end;
end;

initialization
  RegisterTest(TLayoutModelTests);

end.
