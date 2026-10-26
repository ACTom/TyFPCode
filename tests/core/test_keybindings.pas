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

initialization
  RegisterTest(TKeybindingRegistryTests);

end.
