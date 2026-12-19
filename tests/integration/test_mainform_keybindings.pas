unit test_mainform_keybindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.keybindings, tyfpcode.app.quickpick, tyfpcode.core.settings,
  tyfpcode.mainform,
  test_support;

type
  TMainFormKeybindingsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function RowsText: string;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheOverlayListsEveryShippedCommand;
    procedure SeededConflictSurfacesRowPlusMovesEffectiveBinding;
    procedure DismissingChangesNothing;
    procedure TheCommandCenterOpensTheKeyboardShortcuts;
  end;

implementation

const
  ShippedCommandIds: array[0..27] of string = (
    'workbench.open', 'workbench.save', 'workbench.build',
    'workbench.run', 'workbench.stop', 'workbench.startcenter',
    'workbench.bindtoolchain', 'workbench.find', 'workbench.complete',
    'workbench.definition', 'workbench.references', 'workbench.terminal',
    'workbench.runprofile', 'workbench.buildcontext', 'workbench.launch',
    'workbench.toolchain', 'workbench.operations', 'workbench.rename',
    'workbench.notifications', 'workbench.newitem', 'workbench.deploy',
    'workbench.debug.start', 'workbench.debug.pause',
    'workbench.debug.stepover', 'workbench.debug.stepinto',
    'workbench.debug.stepout', 'workbench.debug.stop',
    'workbench.debug.togglebreakpoint');

procedure TMainFormKeybindingsTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormKeybindingsTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormKeybindingsTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FRoot := CreateTestDirectory('tyfpcode-keybindings-');
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormKeybindingsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
  StateDirectory: string;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  RestoreUserSettings;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the keybindings temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormKeybindingsTests.RowsText: string;
var
  Index: Integer;
  Titles: TStringArray;
begin
  Titles := FForm.QuickPickTitlesForTest;
  Result := '';
  for Index := 0 to High(Titles) do
    Result := Result + Titles[Index] + LineEnding;
end;

procedure TMainFormKeybindingsTests.TheOverlayListsEveryShippedCommand;
var
  I: Integer;
begin
  FForm.OpenKeybindings;
  AssertEquals('every shipped command lists', 28,
    Length(FForm.QuickPickTitlesForTest));
  for I := 0 to High(ShippedCommandIds) do
    AssertTrue('the shipped command lists: ' + ShippedCommandIds[I],
      Pos(ShippedCommandIds[I], RowsText) > 0);
  AssertTrue('the open default chord lists', Pos('Ctrl+O', RowsText) > 0);
  AssertTrue('the run default chord lists', Pos('F9', RowsText) > 0);
  AssertTrue('the rename default chord lists',
    Pos('F2 workbench.rename', RowsText) > 0);
  AssertTrue('unbound commands list as unbound', Pos('unbound', RowsText) > 0);
  AssertTrue('the step over chord lists',
    Pos('F8 workbench.debug.stepover', RowsText) > 0);
  AssertTrue('the start debugging chord lists',
    Pos('Shift+F9 workbench.debug.start', RowsText) > 0);
  AssertTrue('the overlay is visible', FForm.QuickPickShowing);
end;

procedure TMainFormKeybindingsTests.SeededConflictSurfacesRowPlusMovesEffectiveBinding;
var
  Found: TTyKeybinding;
begin
  FForm.RegisterKeybindingForTest('workbench.open', 'Ctrl+Shift+O', '',
    '', 10, 'user');
  FForm.RegisterKeybindingForTest('workbench.quickopen', 'Ctrl+O', '',
    '', 10, 'user');
  AssertTrue('the seeded binding resolves',
    FForm.Keybindings.TryEffectiveBinding('workbench.open', '', '',
      Found));
  AssertEquals('the seeded record moves the effective binding',
    'Ctrl+Shift+O', Found.Chord);
  FForm.OpenKeybindings;
  AssertEquals('twenty-eight commands plus one conflict row', 29,
    Length(FForm.QuickPickTitlesForTest));
  AssertTrue('the conflict row names the winner',
    Pos('workbench.quickopen', RowsText) > 0);
  AssertTrue('the conflict row names shadowing', Pos('shadows', RowsText) > 0);
  AssertTrue('the conflict row names the chord', Pos('Ctrl+O', RowsText) > 0);
end;

procedure TMainFormKeybindingsTests.DismissingChangesNothing;
var
  CountBefore: Integer;
  Found: TTyKeybinding;
begin
  CountBefore := FForm.Keybindings.BindingCount;
  FForm.OpenKeybindings;
  FForm.InvokeQuickPickItemForTest('workbench.open');
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
  AssertEquals('invoking rebinds nothing', CountBefore,
    FForm.Keybindings.BindingCount);
  AssertTrue('the open binding survives',
    FForm.Keybindings.TryEffectiveBinding('workbench.open', '', '',
      Found));
  AssertEquals('Ctrl+O', Found.Chord);
  FForm.OpenKeybindings;
  FForm.CloseQuickPick;
  AssertEquals('closing rebinds nothing', CountBefore,
    FForm.Keybindings.BindingCount);
end;

procedure TMainFormKeybindingsTests.TheCommandCenterOpensTheKeyboardShortcuts;
begin
  FForm.FilterCommandCenter(CommandTitleKeybindings);
  FForm.InvokeQuickPickItemForTest('workbench.keybindings');
  AssertTrue('the Command Center opens the keyboard shortcuts',
    FForm.QuickPickListForTest = qplKeybindings);
end;

initialization
  RegisterTest(TMainFormKeybindingsTests);

end.
