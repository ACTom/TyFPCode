unit test_termtabs;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.process, tyfpcode.term.session, tyfpcode.term.tabs;

type
  TTabFakeProvider = class(TInterfacedObject, ITyTerminalProvider)
  private
    FExitCode: Integer;
    FHasExit: Boolean;
    FOutputQueue: UTF8String;
    FRunning: Boolean;
    FStarted: Boolean;
  public
    function ProviderKind: string;
    function IsTerminalEmulator: Boolean;
    function SessionLabel: string;
    function IsRunning: Boolean;
    function TryGetExitCode(out AExitCode: Integer): Boolean;
    function TryStart(const AExecutable: string;
      const AArguments: TProcessArguments;
      const AWorkingDirectory: string; ACols, ARows: Integer;
      ARequirePty: Boolean; out AError: string): Boolean;
    procedure Resize(ACols, ARows: Integer);
    procedure WriteInput(const AData: UTF8String);
    function DrainOutput: UTF8String;
    procedure Stop;
    procedure QueueOutput(const AText: UTF8String);
    procedure SetExited(AExitCode: Integer);
  end;

  TTerminalTabListTests = class(TTestCase)
  private
    function NewList: TTyTerminalTabList;
    function NewTabProfile: TTyShellProfile;
    function AddOpenedTab(ATabs: TTyTerminalTabList;
      out AProvider: TTabFakeProvider): TTyTerminalSession;
  published
    procedure TabListAddsASecondSessionKeepingTheFirstTranscript;
    procedure TabListSwitchingExposesTheOtherSession;
    procedure TabListPollAllKeepsBackgroundTranscripts;
    procedure TabListClosingTheActiveTabFallsBackToFirst;
    procedure TabTitleDefaultsToSessionIdentity;
    procedure RenameTabStoresTitleAndBlankFallsBackToIdentity;
    procedure ClosingShiftsTitlesWithTheirTabs;
    procedure ClosingATabBeforeTheActiveKeepsTheActiveSession;
    procedure ClosingAllTabsThenAddingContinuesNumbering;
    procedure CloseActiveOnEmptyStaysEmpty;
    procedure MovingActiveLeftSwapsWithItsPredecessor;
    procedure MovingActiveRightAtTheEdgeStaysPut;
    procedure MovingWithASingleTabStaysPut;
    procedure RenameActiveStoresTheTrimmedTitle;
    procedure RenameActiveBlankFallsBackToIdentity;
    procedure RenameActiveOnEmptyStaysEmpty;
    procedure IsTabRunningTrueWhileChildRuns;
    procedure IsTabRunningFalseAfterChildExits;
    procedure IsTabRunningPastTheLastTabRaises;
    procedure NeverOpenedTabIsNotExited;
    procedure RunningChildIsNotExited;
    procedure ExitedChildReportsExited;
    procedure IsTabExitedPastTheLastTabRaises;
    procedure RefusedOpenNeverLatchesEverOpened;
    procedure DefaultTabColorIsEmpty;
    procedure SetTabColorStoresTheTrimmedValue;
    procedure SetTabColorEmptyClearsTheColor;
    procedure SetTabColorPastTheLastTabRaises;
    procedure ClosingAndMovingCarryColorsWithTheirTabs;
    procedure DefaultTabIconIsEmpty;
    procedure SetTabIconStoresTheTrimmedValue;
    procedure SetTabIconEmptyClearsTheIcon;
    procedure SetTabIconPastTheLastTabRaises;
    procedure ClosingAndMovingCarryIconsWithTheirTabs;
    procedure ExplicitDirectoryIsStored;
    procedure DefaultDirectoryIsEmpty;
    procedure MovingCarriesTheWorkingDirectory;
  end;

implementation

function TTabFakeProvider.ProviderKind: string;
begin
  Result := 'tab-fake-console';
end;

function TTabFakeProvider.IsTerminalEmulator: Boolean;
begin
  Result := False;
end;

function TTabFakeProvider.SessionLabel: string;
begin
  Result := 'tab fake session';
end;

function TTabFakeProvider.IsRunning: Boolean;
begin
  Result := FRunning;
end;

function TTabFakeProvider.TryGetExitCode(
  out AExitCode: Integer): Boolean;
begin
  AExitCode := 0;
  if not FStarted then
    Exit(False);
  if not FHasExit then
    Exit(False);
  AExitCode := FExitCode;
  Result := True;
end;

function TTabFakeProvider.TryStart(const AExecutable: string;
  const AArguments: TProcessArguments; const AWorkingDirectory: string;
  ACols, ARows: Integer; ARequirePty: Boolean;
  out AError: string): Boolean;
begin
  if ARequirePty then
  begin
    AError := 'the tab fake refuses a PTY demand';
    Exit(False);
  end;
  FStarted := True;
  FHasExit := False;
  FExitCode := 0;
  FRunning := True;
  AError := '';
  Result := True;
end;

procedure TTabFakeProvider.Resize(ACols, ARows: Integer);
begin
end;

procedure TTabFakeProvider.WriteInput(const AData: UTF8String);
begin
end;

function TTabFakeProvider.DrainOutput: UTF8String;
begin
  Result := FOutputQueue;
  FOutputQueue := '';
end;

procedure TTabFakeProvider.Stop;
begin
  FRunning := False;
end;

procedure TTabFakeProvider.QueueOutput(const AText: UTF8String);
begin
  FOutputQueue := FOutputQueue + AText;
end;

procedure TTabFakeProvider.SetExited(AExitCode: Integer);
begin
  FRunning := False;
  FHasExit := True;
  FExitCode := AExitCode;
end;

function TTerminalTabListTests.NewList: TTyTerminalTabList;
begin
  Result := TTyTerminalTabList.Create;
end;

function TTerminalTabListTests.NewTabProfile: TTyShellProfile;
begin
  Result.Name := 'tabcmd';
  Result.Executable := 'tabcmd.exe';
  Result.AllocatesConsoleWindow := True;
end;

function TTerminalTabListTests.AddOpenedTab(
  ATabs: TTyTerminalTabList;
  out AProvider: TTabFakeProvider): TTyTerminalSession;
var
  ErrorText: string;
  ProviderRef: ITyTerminalProvider;
begin
  AProvider := TTabFakeProvider.Create;
  ProviderRef := AProvider;
  Result := ATabs.AddSession(NewTabProfile, TerminalDefaultCols,
    TerminalDefaultRows, 0, ProviderRef);
  ErrorText := '';
  if not Result.Open(ErrorText) then
    Fail('the tab session opens; ' + ErrorText);
end;

procedure TTerminalTabListTests.TabListAddsASecondSessionKeepingTheFirstTranscript;
var
  First, Second: TTyTerminalSession;
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    First := AddOpenedTab(Tabs, FirstProvider);
    Second := AddOpenedTab(Tabs, SecondProvider);
    AssertEquals('two tabs are owned', 2, Tabs.Count);
    AssertEquals('the first tab keeps its identity', 'term-1',
      First.Id);
    AssertEquals('the second tab keeps its identity', 'term-2',
      Second.Id);
    AssertEquals('adding activates the new tab', 1, Tabs.ActiveIndex);
    AssertTrue('the active tab is the second session',
      Tabs.Active = Second);
    FirstProvider.QueueOutput('first-says-hi');
    Tabs.PollAll;
    AssertTrue('the first transcript survives the second open',
      Pos('first-says-hi', string(First.Transcript)) > 0);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.TabListSwitchingExposesTheOtherSession;
var
  First, Second: TTyTerminalSession;
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    First := AddOpenedTab(Tabs, FirstProvider);
    Second := AddOpenedTab(Tabs, SecondProvider);
    Tabs.SwitchTo(0);
    AssertEquals('switching selects the first tab', 0,
      Tabs.ActiveIndex);
    AssertTrue('the first session is active', Tabs.Active = First);
    Tabs.SwitchTo(1);
    AssertEquals('switching back selects the second tab', 1,
      Tabs.ActiveIndex);
    AssertTrue('the second session is active again',
      Tabs.Active = Second);
    try
      Tabs.SwitchTo(7);
      Fail('switching past the last tab is refused');
    except
      on ETyTerminalTabError do ;
    end;
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.TabListPollAllKeepsBackgroundTranscripts;
var
  First, Second: TTyTerminalSession;
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    First := AddOpenedTab(Tabs, FirstProvider);
    Second := AddOpenedTab(Tabs, SecondProvider);
    AssertTrue('the second tab stays active', Tabs.Active = Second);
    FirstProvider.QueueOutput('background-line');
    Tabs.PollAll;
    AssertTrue('a background tab keeps its transcript unswitched',
      Pos('background-line', string(First.Transcript)) > 0);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.TabListClosingTheActiveTabFallsBackToFirst;
var
  First: TTyTerminalSession;
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    First := AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    Tabs.CloseActive;
    AssertEquals('closing leaves one tab', 1, Tabs.Count);
    AssertEquals('closing the active tab falls back to first', 0,
      Tabs.ActiveIndex);
    AssertTrue('the first session stays active', Tabs.Active = First);
    Tabs.CloseActive;
    AssertEquals('closing the last tab empties the list', 0,
      Tabs.Count);
    AssertTrue('an empty list names no active session',
      Tabs.Active = nil);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.TabTitleDefaultsToSessionIdentity;
var
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    AssertEquals('the first tab title defaults to identity', 'term-1',
      Tabs.TabTitle[0]);
    AssertEquals('the second tab title defaults to identity', 'term-2',
      Tabs.TabTitle[1]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.RenameTabStoresTitleAndBlankFallsBackToIdentity;
var
  FirstProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    Tabs.RenameTab(0, 'shell-a');
    AssertEquals('a rename stores its title', 'shell-a',
      Tabs.TabTitle[0]);
    Tabs.RenameTab(0, '');
    AssertEquals('an empty rename falls back to identity', 'term-1',
      Tabs.TabTitle[0]);
    Tabs.RenameTab(0, '   ');
    AssertEquals('a blank rename falls back to identity', 'term-1',
      Tabs.TabTitle[0]);
    try
      Tabs.RenameTab(7, 'x');
      Fail('renaming past the last tab is refused');
    except
      on ETyTerminalTabError do ;
    end;
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.ClosingShiftsTitlesWithTheirTabs;
var
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    Tabs.RenameTab(1, 'keep-me');
    Tabs.CloseAt(0);
    AssertEquals('closing leaves one tab', 1, Tabs.Count);
    AssertEquals('the surviving tab keeps its title', 'keep-me',
      Tabs.TabTitle[0]);
    AssertEquals('the surviving tab keeps its identity', 'term-2',
      Tabs.Tabs[0].Id);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.ClosingATabBeforeTheActiveKeepsTheActiveSession;
var
  Second: TTyTerminalSession;
  FirstProvider, SecondProvider, ThirdProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    Second := AddOpenedTab(Tabs, SecondProvider);
    AddOpenedTab(Tabs, ThirdProvider);
    Tabs.SwitchTo(1);
    Tabs.CloseAt(0);
    AssertEquals('closing an earlier tab leaves two tabs', 2, Tabs.Count);
    AssertEquals('closing an earlier tab keeps the active slot', 0,
      Tabs.ActiveIndex);
    AssertTrue('closing an earlier tab keeps the active session',
      Tabs.Active = Second);
    AssertEquals('the surviving first tab keeps its identity', 'term-2',
      Tabs.Tabs[0].Id);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.ClosingAllTabsThenAddingContinuesNumbering;
var
  Rebuilt: TTyTerminalSession;
  FirstProvider, SecondProvider, RebuiltProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    Tabs.CloseActive;
    Tabs.CloseActive;
    AssertEquals('closing all tabs empties the list', 0, Tabs.Count);
    AssertTrue('an empty list names no active session',
      Tabs.Active = nil);
    AssertEquals('an empty list names no active slot', -1,
      Tabs.ActiveIndex);
    Rebuilt := AddOpenedTab(Tabs, RebuiltProvider);
    AssertEquals('numbering continues after empty', 'term-3',
      Rebuilt.Id);
    AssertEquals('rebuilding activates the new tab', 0,
      Tabs.ActiveIndex);
    AssertEquals('the rebuilt title defaults to identity', 'term-3',
      Tabs.TabTitle[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.CloseActiveOnEmptyStaysEmpty;
var
  FirstProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    Tabs.CloseActive;
    AssertEquals('closing an empty list leaves it empty', 0, Tabs.Count);
    AssertTrue('an empty list names no active session',
      Tabs.Active = nil);
    AssertEquals('an empty list names no active slot', -1,
      Tabs.ActiveIndex);
    AddOpenedTab(Tabs, FirstProvider);
    Tabs.CloseActive;
    Tabs.CloseActive;
    AssertEquals('closing twice after one tab empties the list', 0,
      Tabs.Count);
    AssertTrue('an empty list names no active session',
      Tabs.Active = nil);
    AssertEquals('an empty list names no active slot', -1,
      Tabs.ActiveIndex);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.MovingActiveLeftSwapsWithItsPredecessor;
var
  First, Second: TTyTerminalSession;
  FirstProvider, SecondProvider, ThirdProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    First := AddOpenedTab(Tabs, FirstProvider);
    Second := AddOpenedTab(Tabs, SecondProvider);
    AddOpenedTab(Tabs, ThirdProvider);
    Tabs.SwitchTo(1);
    Tabs.RenameTab(1, 'mid');
    Tabs.MoveActive(-1);
    AssertEquals('moving left keeps three tabs', 3, Tabs.Count);
    AssertEquals('moving left selects the first slot', 0,
      Tabs.ActiveIndex);
    AssertTrue('moving left keeps the active session',
      Tabs.Active = Second);
    AssertEquals('moving left swaps the first identity', 'term-2',
      Tabs.Tabs[0].Id);
    AssertEquals('moving left swaps the second identity', 'term-1',
      Tabs.Tabs[1].Id);
    AssertEquals('moving left swaps the first title', 'mid',
      Tabs.TabTitle[0]);
    AssertEquals('moving left swaps the second title', 'term-1',
      Tabs.TabTitle[1]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.MovingActiveRightAtTheEdgeStaysPut;
var
  First, Second: TTyTerminalSession;
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    First := AddOpenedTab(Tabs, FirstProvider);
    Second := AddOpenedTab(Tabs, SecondProvider);
    Tabs.MoveActive(1);
    AssertEquals('moving right at the edge keeps two tabs', 2,
      Tabs.Count);
    AssertEquals('moving right at the edge keeps the last slot', 1,
      Tabs.ActiveIndex);
    AssertTrue('moving right at the edge keeps the active session',
      Tabs.Active = Second);
    AssertEquals('moving right at the edge keeps the first identity',
      'term-1', Tabs.Tabs[0].Id);
    AssertEquals('moving right at the edge keeps the second identity',
      'term-2', Tabs.Tabs[1].Id);
    Tabs.SwitchTo(0);
    Tabs.MoveActive(1);
    AssertEquals('moving right selects the last slot', 1,
      Tabs.ActiveIndex);
    AssertTrue('moving right keeps the moved session',
      Tabs.Active = First);
    AssertEquals('moving right swaps the first identity', 'term-2',
      Tabs.Tabs[0].Id);
    AssertEquals('moving right swaps the second identity', 'term-1',
      Tabs.Tabs[1].Id);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.MovingWithASingleTabStaysPut;
var
  Only: TTyTerminalSession;
  OnlyProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    Only := AddOpenedTab(Tabs, OnlyProvider);
    Tabs.MoveActive(-1);
    AssertEquals('moving a single tab left keeps one tab', 1,
      Tabs.Count);
    AssertEquals('moving a single tab left keeps the slot', 0,
      Tabs.ActiveIndex);
    AssertTrue('moving a single tab left keeps the session',
      Tabs.Active = Only);
    Tabs.MoveActive(1);
    AssertEquals('moving a single tab right keeps one tab', 1,
      Tabs.Count);
    AssertEquals('moving a single tab right keeps the slot', 0,
      Tabs.ActiveIndex);
    AssertTrue('moving a single tab right keeps the session',
      Tabs.Active = Only);
    Tabs.MoveActive(0);
    AssertEquals('moving a single tab nowhere keeps one tab', 1,
      Tabs.Count);
    AssertEquals('moving a single tab nowhere keeps the slot', 0,
      Tabs.ActiveIndex);
    AssertTrue('moving a single tab nowhere keeps the session',
      Tabs.Active = Only);
  finally
    Tabs.Free;
  end;
  Tabs := NewList;
  try
    Tabs.MoveActive(-1);
    Tabs.MoveActive(1);
    AssertEquals('moving on empty keeps it empty', 0, Tabs.Count);
    AssertTrue('moving on empty names no active session',
      Tabs.Active = nil);
    AssertEquals('moving on empty names no active slot', -1,
      Tabs.ActiveIndex);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.RenameActiveStoresTheTrimmedTitle;
var
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    Tabs.RenameActive('  shell-b  ');
    AssertEquals('rename active stores the trimmed title', 'shell-b',
      Tabs.TabTitle[1]);
    AssertEquals('rename active leaves the other title', 'term-1',
      Tabs.TabTitle[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.RenameActiveBlankFallsBackToIdentity;
var
  FirstProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    Tabs.RenameActive('shell-a');
    AssertEquals('rename active stores its title', 'shell-a',
      Tabs.TabTitle[0]);
    Tabs.RenameActive('   ');
    AssertEquals('a blank rename falls back to identity', 'term-1',
      Tabs.TabTitle[0]);
    Tabs.RenameActive('');
    AssertEquals('an empty rename falls back to identity', 'term-1',
      Tabs.TabTitle[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.RenameActiveOnEmptyStaysEmpty;
var
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    Tabs.RenameActive('shell-x');
    AssertEquals('rename on empty leaves it empty', 0, Tabs.Count);
    AssertTrue('rename on empty names no active session',
      Tabs.Active = nil);
    AssertEquals('rename on empty names no active slot', -1,
      Tabs.ActiveIndex);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.IsTabRunningTrueWhileChildRuns;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    AssertTrue('a running child reports running',
      Tabs.IsTabRunning(0));
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.IsTabRunningFalseAfterChildExits;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    TabProvider.SetExited(1);
    Tabs.PollAll;
    AssertFalse('an exited child reports stopped',
      Tabs.IsTabRunning(0));
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.IsTabRunningPastTheLastTabRaises;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    try
      Tabs.IsTabRunning(7);
      Fail('querying past the last tab is refused');
    except
      on ETyTerminalTabError do ;
    end;
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.NeverOpenedTabIsNotExited;
var
  ProviderRef: ITyTerminalProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    ProviderRef := TTabFakeProvider.Create;
    Tabs.AddSession(NewTabProfile, TerminalDefaultCols,
      TerminalDefaultRows, 0, ProviderRef);
    AssertFalse('a never-opened tab is not exited',
      Tabs.IsTabExited(0));
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.RunningChildIsNotExited;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    AssertFalse('a running child is not exited',
      Tabs.IsTabExited(0));
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.ExitedChildReportsExited;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    TabProvider.SetExited(1);
    Tabs.PollAll;
    AssertTrue('an exited child reports exited',
      Tabs.IsTabExited(0));
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.IsTabExitedPastTheLastTabRaises;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    try
      Tabs.IsTabExited(7);
      Fail('querying past the last tab is refused');
    except
      on ETyTerminalTabError do ;
    end;
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.RefusedOpenNeverLatchesEverOpened;
var
  ErrorText: string;
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    ProviderRef := TTabFakeProvider.Create;
    Session := Tabs.AddSession(NewTabProfile, TerminalDefaultCols,
      TerminalDefaultRows, 0, ProviderRef);
    AssertFalse('a refused open fails', Session.Open(True, ErrorText));
    AssertFalse('a refused open never latches ever-opened',
      Session.HasOpened);
    AssertFalse('a refused tab is not exited', Tabs.IsTabExited(0));
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.DefaultTabColorIsEmpty;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    AssertEquals('a fresh tab carries no color', '',
      Tabs.TabColor[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.SetTabColorStoresTheTrimmedValue;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    Tabs.SetTabColor(0, '  red  ');
    AssertEquals('a color stores the trimmed value', 'red',
      Tabs.TabColor[0]);
    Tabs.SetTabColor(0, 'DeepSkyBlue');
    AssertEquals('a color preserves case', 'DeepSkyBlue',
      Tabs.TabColor[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.SetTabColorEmptyClearsTheColor;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    Tabs.SetTabColor(0, 'red');
    Tabs.SetTabColor(0, '');
    AssertEquals('an empty color clears the color', '',
      Tabs.TabColor[0]);
    Tabs.SetTabColor(0, 'red');
    Tabs.SetTabColor(0, '   ');
    AssertEquals('a blank color clears the color', '',
      Tabs.TabColor[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.SetTabColorPastTheLastTabRaises;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    try
      Tabs.SetTabColor(7, 'red');
      Fail('coloring past the last tab is refused');
    except
      on ETyTerminalTabError do ;
    end;
    try
      AssertEquals('unused', '', Tabs.TabColor[7]);
      Fail('reading past the last tab is refused');
    except
      on ETyTerminalTabError do ;
    end;
    AssertEquals('a refused color read leaves one tab', 1,
      Tabs.Count);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.ClosingAndMovingCarryColorsWithTheirTabs;
var
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    Tabs.SetTabColor(1, 'red');
    Tabs.CloseAt(0);
    AssertEquals('closing leaves one tab', 1, Tabs.Count);
    AssertEquals('the surviving tab keeps its color', 'red',
      Tabs.TabColor[0]);
    AssertEquals('the surviving tab keeps its identity', 'term-2',
      Tabs.Tabs[0].Id);
  finally
    Tabs.Free;
  end;
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    Tabs.SetTabColor(0, 'red');
    Tabs.SwitchTo(0);
    Tabs.MoveActive(1);
    AssertEquals('moving selects the next slot', 1,
      Tabs.ActiveIndex);
    AssertEquals('moving carries the color forward', 'red',
      Tabs.TabColor[1]);
    AssertEquals('moving leaves no color behind', '',
      Tabs.TabColor[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.DefaultTabIconIsEmpty;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    AssertEquals('a fresh tab carries no icon', '',
      Tabs.TabIcon[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.SetTabIconStoresTheTrimmedValue;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    Tabs.SetTabIcon(0, '  shell  ');
    AssertEquals('an icon stores the trimmed value', 'shell',
      Tabs.TabIcon[0]);
    Tabs.SetTabIcon(0, 'PowerShell');
    AssertEquals('an icon preserves case', 'PowerShell',
      Tabs.TabIcon[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.SetTabIconEmptyClearsTheIcon;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    Tabs.SetTabIcon(0, 'shell');
    Tabs.SetTabIcon(0, '');
    AssertEquals('an empty icon clears the icon', '',
      Tabs.TabIcon[0]);
    Tabs.SetTabIcon(0, 'shell');
    Tabs.SetTabIcon(0, '   ');
    AssertEquals('a blank icon clears the icon', '',
      Tabs.TabIcon[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.SetTabIconPastTheLastTabRaises;
var
  TabProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, TabProvider);
    try
      Tabs.SetTabIcon(7, 'x');
      Fail('iconing past the last tab is refused');
    except
      on ETyTerminalTabError do ;
    end;
    try
      AssertEquals('unused', '', Tabs.TabIcon[7]);
      Fail('reading past the last tab is refused');
    except
      on ETyTerminalTabError do ;
    end;
    AssertEquals('a refused icon read leaves one tab', 1,
      Tabs.Count);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.ClosingAndMovingCarryIconsWithTheirTabs;
var
  FirstProvider, SecondProvider: TTabFakeProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    Tabs.SetTabIcon(1, 'shell');
    Tabs.CloseAt(0);
    AssertEquals('closing leaves one tab', 1, Tabs.Count);
    AssertEquals('the surviving tab keeps its icon', 'shell',
      Tabs.TabIcon[0]);
    AssertEquals('the surviving tab keeps its identity', 'term-2',
      Tabs.Tabs[0].Id);
  finally
    Tabs.Free;
  end;
  Tabs := NewList;
  try
    AddOpenedTab(Tabs, FirstProvider);
    AddOpenedTab(Tabs, SecondProvider);
    Tabs.SetTabIcon(0, 'shell');
    Tabs.SwitchTo(0);
    Tabs.MoveActive(1);
    AssertEquals('moving selects the next slot', 1,
      Tabs.ActiveIndex);
    AssertEquals('moving carries the icon forward', 'shell',
      Tabs.TabIcon[1]);
    AssertEquals('moving leaves no icon behind', '',
      Tabs.TabIcon[0]);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.ExplicitDirectoryIsStored;
var
  ProviderRef: ITyTerminalProvider;
  Session: TTyTerminalSession;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    ProviderRef := TTabFakeProvider.Create;
    Session := Tabs.AddSession(NewTabProfile, TerminalDefaultCols,
      TerminalDefaultRows, 0, ProviderRef, 'D:\work\alpha');
    AssertEquals('an explicit directory is stored', 'D:\work\alpha',
      Session.WorkingDirectory);
    AssertEquals('the tab keeps its directory', 'D:\work\alpha',
      Tabs.Tabs[0].WorkingDirectory);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.DefaultDirectoryIsEmpty;
var
  TabProvider: TTabFakeProvider;
  Session: TTyTerminalSession;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    Session := AddOpenedTab(Tabs, TabProvider);
    AssertEquals('a default tab carries no directory', '',
      Session.WorkingDirectory);
    AssertEquals('the tab keeps an empty directory', '',
      Tabs.Tabs[0].WorkingDirectory);
  finally
    Tabs.Free;
  end;
end;

procedure TTerminalTabListTests.MovingCarriesTheWorkingDirectory;
var
  First, Second: TTyTerminalSession;
  FirstRef, SecondRef: ITyTerminalProvider;
  Tabs: TTyTerminalTabList;
begin
  Tabs := NewList;
  try
    FirstRef := TTabFakeProvider.Create;
    SecondRef := TTabFakeProvider.Create;
    First := Tabs.AddSession(NewTabProfile, TerminalDefaultCols,
      TerminalDefaultRows, 0, FirstRef, 'D:\work\alpha');
    Second := Tabs.AddSession(NewTabProfile, TerminalDefaultCols,
      TerminalDefaultRows, 0, SecondRef, 'D:\work\beta');
    Tabs.SwitchTo(0);
    Tabs.MoveActive(1);
    AssertEquals('moving selects the next slot', 1,
      Tabs.ActiveIndex);
    AssertTrue('moving keeps the active session',
      Tabs.Active = First);
    AssertTrue('moving swaps the other session',
      Tabs.Tabs[0] = Second);
    AssertEquals('moving carries the directory forward',
      'D:\work\alpha', Tabs.Tabs[1].WorkingDirectory);
    AssertEquals('moving leaves the other directory behind',
      'D:\work\beta', Tabs.Tabs[0].WorkingDirectory);
    Tabs.CloseAt(0);
    AssertEquals('closing leaves one tab', 1, Tabs.Count);
    AssertTrue('the surviving tab keeps its session',
      Tabs.Tabs[0] = First);
    AssertEquals('the surviving tab keeps its directory',
      'D:\work\alpha', Tabs.Tabs[0].WorkingDirectory);
  finally
    Tabs.Free;
  end;
end;

initialization
  RegisterTest(TTerminalTabListTests);

end.
