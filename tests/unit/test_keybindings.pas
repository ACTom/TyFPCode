unit test_keybindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.keybindings;

type
  TKeybindingRegistryTests = class(TTestCase)
  private
    FRegistry: TTyKeybindingRegistry;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RegistrationKeepsCommandId;
    procedure EffectiveBindingPrefersPriorityOverOrder;
    procedure TiesBreakByEarliestRegistration;
    procedure PlatformPlusWhenMismatchRefuses;
    procedure EmptyRecordMatchesAnyContext;
    procedure ShadowingPairsNameWinnerPlusLoser;
    procedure DistinctChordsNeverConflict;
    procedure UnboundCommandsReportNoBinding;
    procedure AUserBindingSilencesTheDefaultOnes;
    procedure AnEmptyUserBindingTakesTheKeyAway;
    procedure ForgettingTheUserBindingBringsTheDefaultBack;
    procedure AChordFindsItsCommandWhereTheFocusIs;
    procedure ABindingOfThePlaceComesFirst;
    procedure AKeyMovedAwayConflictsWithNothing;
  end;

implementation

procedure TKeybindingRegistryTests.SetUp;
begin
  inherited SetUp;
  FRegistry := TTyKeybindingRegistry.Create;
end;

procedure TKeybindingRegistryTests.TearDown;
begin
  FRegistry.Free;
  FRegistry := nil;
  inherited TearDown;
end;

procedure TKeybindingRegistryTests.RegistrationKeepsCommandId;
var
  Found: TTyKeybinding;
begin
  FRegistry.RegisterBinding('workbench.open', 'Ctrl+O', 'editor', '',
    0, 'default');
  AssertTrue('the registered binding resolves',
    FRegistry.TryEffectiveBinding('workbench.open', '', 'editor', Found));
  AssertEquals('workbench.open', Found.CommandId);
  AssertEquals('Ctrl+O', Found.Chord);
  AssertEquals('editor', Found.WhenClause);
  AssertEquals('default', Found.Source);
end;

procedure TKeybindingRegistryTests.EffectiveBindingPrefersPriorityOverOrder;
var
  Found: TTyKeybinding;
begin
  FRegistry.RegisterBinding('workbench.open', 'Ctrl+O', '', '', 0,
    'default');
  FRegistry.RegisterBinding('workbench.open', 'Ctrl+Shift+O', '', '', 10,
    'user');
  AssertTrue('the effective binding resolves',
    FRegistry.TryEffectiveBinding('workbench.open', '', '', Found));
  AssertEquals('priority beats registration order', 'Ctrl+Shift+O',
    Found.Chord);
  AssertEquals('user', Found.Source);
end;

procedure TKeybindingRegistryTests.TiesBreakByEarliestRegistration;
var
  Found: TTyKeybinding;
begin
  FRegistry.RegisterBinding('workbench.save', 'Ctrl+S', '', '', 0,
    'default');
  FRegistry.RegisterBinding('workbench.save', 'Ctrl+Shift+S', '', '', 0,
    'user');
  AssertTrue('the effective binding resolves',
    FRegistry.TryEffectiveBinding('workbench.save', '', '', Found));
  AssertEquals('ties keep the earliest registration', 'Ctrl+S',
    Found.Chord);
end;

procedure TKeybindingRegistryTests.PlatformPlusWhenMismatchRefuses;
var
  Found: TTyKeybinding;
begin
  FRegistry.RegisterBinding('workbench.find', 'Ctrl+F', 'editor', 'win',
    0, 'default');
  AssertFalse('a platform mismatch refuses',
    FRegistry.TryEffectiveBinding('workbench.find', 'linux', 'editor',
      Found));
  AssertFalse('a when mismatch refuses',
    FRegistry.TryEffectiveBinding('workbench.find', 'win', 'terminal',
      Found));
  AssertTrue('the exact context resolves',
    FRegistry.TryEffectiveBinding('workbench.find', 'win', 'editor',
      Found));
  AssertEquals('Ctrl+F', Found.Chord);
end;

procedure TKeybindingRegistryTests.EmptyRecordMatchesAnyContext;
var
  Found: TTyKeybinding;
begin
  FRegistry.RegisterBinding('workbench.save', 'Ctrl+S', '', '', 0,
    'default');
  AssertTrue('a global record matches one context',
    FRegistry.TryEffectiveBinding('workbench.save', 'win', 'editor',
      Found));
  AssertTrue('a global record matches another context',
    FRegistry.TryEffectiveBinding('workbench.save', 'linux', 'terminal',
      Found));
end;

procedure TKeybindingRegistryTests.ShadowingPairsNameWinnerPlusLoser;
var
  Listed: TTyConflicts;
begin
  FRegistry.RegisterBinding('workbench.open', 'Ctrl+O', '', '', 0,
    'default');
  FRegistry.RegisterBinding('workbench.quickopen', 'Ctrl+O', '', '', 10,
    'user');
  Listed := FRegistry.ListConflicts;
  AssertEquals('one shadowing pair lists', 1, Length(Listed));
  AssertEquals('Ctrl+O', Listed[0].Chord);
  AssertEquals('the winner is named', 'workbench.quickopen',
    Listed[0].WinnerId);
  AssertEquals('the loser is named', 'workbench.open', Listed[0].LoserId);
end;

procedure TKeybindingRegistryTests.DistinctChordsNeverConflict;
begin
  FRegistry.RegisterBinding('workbench.open', 'Ctrl+O', '', '', 0,
    'default');
  FRegistry.RegisterBinding('workbench.save', 'Ctrl+S', '', '', 0,
    'default');
  AssertEquals('distinct chords never conflict', 0,
    Length(FRegistry.ListConflicts));
end;

procedure TKeybindingRegistryTests.UnboundCommandsReportNoBinding;
var
  Found: TTyKeybinding;
begin
  AssertFalse('an unbound command reports no binding',
    FRegistry.TryEffectiveBinding('workbench.startcenter', '', '', Found));
end;

procedure TKeybindingRegistryTests.AUserBindingSilencesTheDefaultOnes;
begin
  FRegistry.RegisterBinding('a', 'Ctrl+Space', '', '', 0, 'default');
  FRegistry.RegisterBinding('a', 'Ctrl+J', '', '', 0, 'default');
  AssertEquals('both defaults hold', 2, Length(FRegistry.BindingsOf('a')));
  AssertEquals('the first is shown', 'Ctrl+Space', FRegistry.ChordOf('a'));
  FRegistry.RegisterBinding('a', 'ctrl+alt+k', '', '', 10, 'user');
  AssertEquals('one is left', 1, Length(FRegistry.BindingsOf('a')));
  AssertEquals('in its usual form', 'Ctrl+Alt+K', FRegistry.ChordOf('a'));
  AssertEquals('the old key runs nothing', 0,
    Length(FRegistry.CommandsFor('Ctrl+J', [])));
  AssertEquals('the new one does', 1,
    Length(FRegistry.CommandsFor('Ctrl+Alt+K', [])));
end;

procedure TKeybindingRegistryTests.AnEmptyUserBindingTakesTheKeyAway;
var
  Found: TTyKeybinding;
begin
  FRegistry.RegisterBinding('a', 'F9', '', '', 0, 'default');
  FRegistry.RegisterBinding('a', '', '', '', 10, 'user');
  AssertEquals('no key is shown', '', FRegistry.ChordOf('a'));
  AssertFalse('none is in force',
    FRegistry.TryEffectiveBinding('a', '', '', Found));
  AssertEquals('and F9 runs nothing', 0,
    Length(FRegistry.CommandsFor('F9', [])));
end;

procedure TKeybindingRegistryTests.ForgettingTheUserBindingBringsTheDefaultBack;
begin
  FRegistry.RegisterBinding('a', 'F9', '', '', 0, 'default');
  FRegistry.RegisterBinding('b', 'F8', '', '', 10, 'user');
  FRegistry.RegisterBinding('a', 'F10', '', '', 10, 'user');
  FRegistry.Forget('a', 'user');
  AssertEquals('the default is back', 'F9', FRegistry.ChordOf('a'));
  AssertEquals('another command keeps its own', 'F8',
    FRegistry.ChordOf('b'));
end;

procedure TKeybindingRegistryTests.AChordFindsItsCommandWhereTheFocusIs;
var
  Found: TStringArray;
begin
  FRegistry.RegisterBinding('undo', 'Ctrl+Z', 'editor', '', 0, 'default');
  AssertEquals('not in a text field', 0,
    Length(FRegistry.CommandsFor('Ctrl+Z', [])));
  AssertEquals('nor in the terminal', 0,
    Length(FRegistry.CommandsFor('Ctrl+Z', ['terminal'])));
  Found := FRegistry.CommandsFor('Ctrl+Z', ['editor']);
  AssertEquals('but in the editor', 1, Length(Found));
  AssertEquals('undo', Found[0]);
end;

procedure TKeybindingRegistryTests.ABindingOfThePlaceComesFirst;
var
  Found: TStringArray;
begin
  FRegistry.RegisterBinding('anywhere', 'F5', '', '', 0, 'default');
  FRegistry.RegisterBinding('here', 'F5', 'editor', '', 0, 'default');
  Found := FRegistry.CommandsFor('F5', ['editor']);
  AssertEquals('both are found', 2, Length(Found));
  AssertEquals('the one of the place first', 'here', Found[0]);
  Found := FRegistry.CommandsFor('F5', []);
  AssertEquals('elsewhere only the general one', 1, Length(Found));
  AssertEquals('anywhere', Found[0]);
  FRegistry.RegisterBinding('mine', 'F5', '', '', 10, 'user');
  AssertEquals('what the user bound comes before both', 'mine',
    FRegistry.CommandsFor('F5', ['editor'])[0]);
end;

procedure TKeybindingRegistryTests.AKeyMovedAwayConflictsWithNothing;
begin
  FRegistry.RegisterBinding('a', 'F9', '', '', 0, 'default');
  FRegistry.RegisterBinding('a', 'F10', '', '', 10, 'user');
  FRegistry.RegisterBinding('b', 'F9', '', '', 10, 'user');
  AssertEquals('F9 is free for b', 0, Length(FRegistry.ListConflicts));
  FRegistry.RegisterBinding('c', 'F10', '', '', 0, 'default');
  AssertEquals('F10 is not for c', 1, Length(FRegistry.ListConflicts));
end;

initialization
  RegisterTest(TKeybindingRegistryTests);

end.
