unit test_keyassign;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.app.commands,
  tyfpcode.app.keyassign, tyfpcode.app.keybindings, tyfpcode.core.settings;

type
  TKeyAssignmentTests = class(TTestCase)
  private
    FKeys: TTyKeybindingRegistry;
    FKeyset: TTyKeyAssignments;
    FRoot: string;
    FSettings: TTyUserSettings;
    procedure Restart;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnAssignedKeyIsThereAfterARestart;
    procedure ARemovedKeyStaysAway;
    procedure TheDefaultComesBack;
    procedure TheDefaultItselfIsNotWritten;
    procedure WhoHasAKeyIsNamed;
    procedure AWordThatIsNoKeyIsRefused;
    procedure AllGoBackAtOnce;
    procedure AKeyThatTypesIsRefused;
    procedure AKeyBelongsToTheLastWhoTookIt;
    procedure ShiftTabUnindents;
  end;

implementation

uses
  tyfpcode.app.keychords, test_support;

procedure TKeyAssignmentTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-keys-');
  Restart;
end;

procedure TKeyAssignmentTests.TearDown;
var
  FailedPath: string;
begin
  FKeyset.Free;
  FKeys.Free;
  FSettings.Free;
  RemoveTestTree(FRoot, GetTickCount64 + TestTreeRemovalDeadlineMs,
    FailedPath);
  inherited TearDown;
end;

procedure TKeyAssignmentTests.Restart;
begin
  if Assigned(FSettings) then
    FSettings.Save;
  FreeAndNil(FKeyset);
  FreeAndNil(FKeys);
  FreeAndNil(FSettings);
  FSettings := TTyUserSettings.Create(FRoot);
  FSettings.Load;
  FKeys := TTyKeybindingRegistry.Create;
  RegisterWorkbenchKeys(FKeys);
  FKeyset := TTyKeyAssignments.Create(FKeys, FSettings);
  FKeyset.Load;
end;

procedure TKeyAssignmentTests.AnAssignedKeyIsThereAfterARestart;
begin
  AssertFalse('the default', FKeyset.IsChanged('workbench.build'));
  AssertTrue(FKeyset.Assign('workbench.build', 'ctrl+shift+b'));
  AssertEquals('at once', 'Ctrl+Shift+B', FKeys.ChordOf('workbench.build'));
  Restart;
  AssertEquals('and later', 'Ctrl+Shift+B',
    FKeys.ChordOf('workbench.build'));
  AssertTrue('it is marked', FKeyset.IsChanged('workbench.build'));
  AssertEquals('the old key is free', 0,
    Length(FKeys.CommandsFor('Ctrl+F9', [])));
end;

procedure TKeyAssignmentTests.ARemovedKeyStaysAway;
begin
  FKeyset.Remove('workbench.build');
  Restart;
  AssertEquals('', FKeys.ChordOf('workbench.build'));
  FKeyset.Remove('workbench.about');
  AssertFalse('a command without a key has nothing to lose',
    FKeyset.IsChanged('workbench.about'));
end;

procedure TKeyAssignmentTests.TheDefaultComesBack;
begin
  FKeyset.Assign('workbench.build', 'F10');
  FKeyset.Reset('workbench.build');
  AssertEquals('Ctrl+F9', FKeys.ChordOf('workbench.build'));
  AssertFalse(FKeyset.IsChanged('workbench.build'));
end;

procedure TKeyAssignmentTests.TheDefaultItselfIsNotWritten;
begin
  FKeyset.Assign('workbench.build', 'F10');
  FKeyset.Assign('workbench.build', 'Ctrl+F9');
  AssertFalse('it is the default again',
    FKeyset.IsChanged('workbench.build'));
end;

procedure TKeyAssignmentTests.WhoHasAKeyIsNamed;
var
  Rivals: TStringArray;
begin
  Rivals := FKeyset.Rivals('workbench.build', 'Ctrl+S');
  AssertEquals(1, Length(Rivals));
  AssertEquals('workbench.save', Rivals[0]);
  AssertEquals('a command is no rival of itself', 0,
    Length(FKeyset.Rivals('workbench.save', 'Ctrl+S')));
  FKeyset.Remove('workbench.save');
  AssertEquals('a key taken away is free', 0,
    Length(FKeyset.Rivals('workbench.build', 'Ctrl+S')));
end;

procedure TKeyAssignmentTests.AWordThatIsNoKeyIsRefused;
begin
  AssertFalse(FKeyset.Assign('workbench.build', 'Ctrl+Something'));
  AssertFalse(FKeyset.Assign('no.such.command', 'F10'));
  AssertEquals('Ctrl+F9', FKeys.ChordOf('workbench.build'));
  FSettings.Values['keys.workbench.build'] := 'rubbish';
  Restart;
  AssertEquals('nor from the file', 'Ctrl+F9',
    FKeys.ChordOf('workbench.build'));
end;

procedure TKeyAssignmentTests.AllGoBackAtOnce;
begin
  FKeyset.Assign('workbench.build', 'F10');
  FKeyset.Remove('workbench.save');
  FKeyset.ResetAll;
  AssertEquals('Ctrl+F9', FKeys.ChordOf('workbench.build'));
  AssertEquals('Ctrl+S', FKeys.ChordOf('workbench.save'));
end;

procedure TKeyAssignmentTests.AKeyThatTypesIsRefused;
const
  Typing: array[0..6] of string = ('A', 'Shift+A', '5', 'Enter', 'Backspace',
    'Left', 'Shift+Space');
var
  Chord: string;
begin
  for Chord in Typing do
  begin
    AssertFalse(Chord + ' is needed for typing', FKeyset.Assign(
      'workbench.run', Chord));
    FSettings.Values['keys.workbench.run'] := Chord;
    FKeyset.Load;
    AssertEquals(Chord + ' in the file is passed over', 'F9',
      FKeys.ChordOf('workbench.run'));
  end;
  AssertTrue(FKeyset.Assign('workbench.run', 'Shift+F4'));
  AssertTrue(FKeyset.Assign('workbench.run', 'Alt+Left'));
  AssertTrue(FKeyset.Assign('workbench.run', 'Ctrl+Shift+A'));
end;

procedure TKeyAssignmentTests.AKeyBelongsToTheLastWhoTookIt;
begin
  FKeyset.Assign('workbench.run', 'Ctrl+Alt+K');
  FKeyset.Assign('workbench.build', 'Ctrl+Alt+K');
  AssertEquals('the last one has it', 'workbench.build',
    string.Join(',', FKeys.CommandsFor('Ctrl+Alt+K', [''])));
  AssertEquals('the first one has its own again', 'F9',
    FKeys.ChordOf('workbench.run'));
  Restart;
  AssertEquals('later too', 'workbench.build',
    string.Join(',', FKeys.CommandsFor('Ctrl+Alt+K', [''])));
end;

procedure TKeyAssignmentTests.ShiftTabUnindents;
begin
  AssertEquals('editor.unindent', string.Join(',',
    FKeys.CommandsFor('Shift+Tab', [PlaceEditor, ''])));
  AssertEquals('editor.zoomin', string.Join(',',
    FKeys.CommandsFor(ChordText($6B, [ssCtrl]), [''])));
  AssertEquals('editor.zoomout', string.Join(',',
    FKeys.CommandsFor(ChordText($6D, [ssCtrl]), [''])));
end;

initialization
  RegisterTest(TKeyAssignmentTests);

end.
