unit test_mainform_keybindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.keybindings, tyfpcode.app.quickpick, tyfpcode.core.settings,
  tyfpcode.mainform, tyfpcode.app.commands,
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
    procedure TheOverlayListsEveryCommand;
    procedure AConflictSurfacesARowOfItsOwn;
    procedure DismissingChangesNothing;
    procedure TheCommandCenterOpensTheKeyboardShortcuts;
  end;

implementation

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

procedure TMainFormKeybindingsTests.TheOverlayListsEveryCommand;
var
  Spec: TTyCommandSpec;
begin
  FForm.OpenKeybindings;
  AssertEquals('every command lists', Length(WorkbenchCommands),
    Length(FForm.QuickPickTitlesForTest));
  for Spec in WorkbenchCommands do
    AssertTrue('the command lists: ' + Spec.Id,
      Pos(Spec.Id, RowsText) > 0);
  AssertTrue('the open default chord lists', Pos('Ctrl+O', RowsText) > 0);
  AssertTrue('the rename default chord lists',
    Pos('F2 workbench.rename', RowsText) > 0);
  AssertTrue('unbound commands list as unbound', Pos('unbound', RowsText) > 0);
  AssertTrue('the step over chord lists',
    Pos('F8 workbench.debug.stepover', RowsText) > 0);
  AssertTrue('the start debugging chord lists',
    Pos('Shift+F9 workbench.debug.start', RowsText) > 0);
  AssertTrue('the overlay is visible', FForm.QuickPickShowing);
end;

procedure TMainFormKeybindingsTests.AConflictSurfacesARowOfItsOwn;
var
  Found: TTyKeybinding;
begin
  FForm.RegisterKeybindingForTest('workbench.open', 'Ctrl+Shift+O', '',
    '', 10, 'user');
  AssertTrue('the seeded binding resolves',
    FForm.Keybindings.TryEffectiveBinding('workbench.open', '', '',
      Found));
  AssertEquals('the seeded record moves the effective binding',
    'Ctrl+Shift+O', Found.Chord);
  FForm.RegisterKeybindingForTest('workbench.rebuild', 'Ctrl+S', '',
    '', 10, 'user');
  FForm.OpenKeybindings;
  AssertEquals('every command plus one conflict row',
    Length(WorkbenchCommands) + 1, Length(FForm.QuickPickTitlesForTest));
  AssertTrue('the conflict row names winner and loser',
    Pos('CONFLICT Ctrl+S: workbench.rebuild shadows workbench.save',
    RowsText) > 0);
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
