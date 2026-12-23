unit test_warmwindows;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Forms, fpcunit, testregistry,
  tyControls.Edit, tyControls.Panel, tyControls.Popover,
  tyfpcode.ui.warmwindows;

type
  TWarmWindowsTests = class(TTestCase)
  private
    FEdit: TTyEdit;
    FForm: TForm;
    FHidden: TTyPanel;
    FShown: Integer;
    FWarmer: TTyWindowWarmer;
    procedure NoteShow(Sender: TObject);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AHiddenPageGetsItsWindowOnceNobodyActs;
    procedure ThePauseStartsWithTheFirstStep;
    procedure InputPutsItOff;
    procedure ItIsDoneWhenEveryControlHasItsWindow;
    procedure ASlowStepIsFollowedByALongerPause;
    procedure APopoverIsMadeReadyWithoutShowing;
  end;

implementation

type
  TSlowPanel = class(TTyPanel)
  protected
    procedure CreateWnd; override;
  end;

const
  Start = 5000;
  SlowMs = 120;

procedure TSlowPanel.CreateWnd;
begin
  inherited CreateWnd;
  Sleep(SlowMs);
end;

procedure TWarmWindowsTests.SetUp;
begin
  inherited SetUp;
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(40, 40, 320, 240);
  FHidden := TTyPanel.Create(FForm);
  FHidden.Visible := False;
  FHidden.Parent := FForm;
  FEdit := TTyEdit.Create(FForm);
  FEdit.Parent := FHidden;
  FForm.Show;
  Application.ProcessMessages;
  FWarmer := TTyWindowWarmer.Create(FForm);
  FWarmer.NoteInput(Start);
  FShown := 0;
end;

procedure TWarmWindowsTests.TearDown;
begin
  FreeAndNil(FWarmer);
  FreeAndNil(FForm);
  inherited TearDown;
end;

procedure TWarmWindowsTests.NoteShow(Sender: TObject);
begin
  Inc(FShown);
end;

procedure TWarmWindowsTests.AHiddenPageGetsItsWindowOnceNobodyActs;
begin
  AssertFalse('a page never shown has no window', FEdit.HandleAllocated);
  AssertFalse('a hand that just rested is left alone',
    FWarmer.Step(Start + WarmQuietMs - 1));
  AssertFalse('nothing is built yet', FEdit.HandleAllocated);
  AssertTrue('after the pause a page is built',
    FWarmer.Step(Start + WarmQuietMs));
  AssertTrue('with what is on it', FEdit.HandleAllocated);
  AssertFalse('and it stays hidden', FHidden.Visible);
  FHidden.Visible := True;
  AssertTrue('until it is shown', FEdit.IsVisible);
end;

procedure TWarmWindowsTests.ThePauseStartsWithTheFirstStep;
var
  Fresh: TTyWindowWarmer;
begin
  Fresh := TTyWindowWarmer.Create(FForm);
  try
    AssertFalse('a window that just came up is left alone',
      Fresh.Step(Start));
    AssertFalse('for the whole pause',
      Fresh.Step(Start + WarmQuietMs - 1));
    AssertTrue('and then it begins', Fresh.Step(Start + WarmQuietMs));
  finally
    Fresh.Free;
  end;
end;

procedure TWarmWindowsTests.InputPutsItOff;
begin
  FWarmer.NoteInput(Start + 500);
  AssertFalse('the pause counts from the last input',
    FWarmer.Step(Start + WarmQuietMs));
  AssertTrue('and then it goes on',
    FWarmer.Step(Start + 500 + WarmQuietMs));
end;

procedure TWarmWindowsTests.ItIsDoneWhenEveryControlHasItsWindow;
var
  Now: QWord;
begin
  Now := Start + WarmQuietMs;
  while FWarmer.Step(Now) do
    Inc(Now, 60000);
  AssertTrue('nothing is left to build', FWarmer.Done);
  AssertTrue('the page has its window', FEdit.HandleAllocated);
end;

procedure TWarmWindowsTests.ASlowStepIsFollowedByALongerPause;
var
  Later: TTyPanel;
  Slow: TSlowPanel;
begin
  FHidden.HandleNeeded;
  Slow := TSlowPanel.Create(FForm);
  Slow.Visible := False;
  Slow.Parent := FForm;
  Later := TTyPanel.Create(FForm);
  Later.Visible := False;
  Later.Parent := FForm;
  AssertTrue('the slow page is built', FWarmer.Step(Start + WarmQuietMs));
  AssertTrue('and it is the one', Slow.HandleAllocated);
  AssertFalse('a page that took long is not followed at once',
    FWarmer.Step(Start + WarmQuietMs + 2 * WarmPauseMs));
  AssertFalse('so the next one waits', Later.HandleAllocated);
  AssertTrue('but not for ever', FWarmer.Step(Start + 60000));
  AssertTrue('and gets its window', Later.HandleAllocated);
end;

procedure TWarmWindowsTests.APopoverIsMadeReadyWithoutShowing;
var
  Popover: TTyPopover;
  Before: THandle;
begin
  Popover := TTyPopover.Create(FForm);
  Popover.AnimationsEnabled := False;
  Popover.Content := FHidden;
  Popover.KeepContent := True;
  Popover.OnShow := @NoteShow;
  Popover.OnHide := @NoteShow;
  FWarmer.AddPopover(Popover);
  AssertTrue('the popover is built first', FWarmer.Step(Start + WarmQuietMs));
  AssertTrue('with what is in it', FEdit.HandleAllocated);
  AssertFalse('it does not show', Popover.Showing);
  AssertEquals('and nobody is told of a show', 0, FShown);
  AssertFalse('then there is nothing left',
    FWarmer.Step(Start + 60000));
  AssertTrue(FWarmer.Done);
  Before := FEdit.Handle;
  Popover.ShowAt(Rect(60, 60, 80, 80));
  AssertTrue('it shows', FEdit.IsVisible);
  AssertTrue('the window made ahead', FEdit.Handle = Before);
  Popover.Hide;
end;

initialization
  RegisterTest(TWarmWindowsTests);

end.
