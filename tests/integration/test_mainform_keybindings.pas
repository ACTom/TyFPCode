unit test_mainform_keybindings;

{$mode objfpc}{$H+}

interface

uses
  tyControls.ListBox,
  Classes, SysUtils, Controls, StdCtrls, fpcunit, testregistry,
  tyfpcode.app.keybindings, tyfpcode.core.settings, tyfpcode.mainform,
  test_support;

type
  TTyControlAccess = class(TControl);

  TMainFormKeybindingsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheOverlayListsEveryShippedCommand;
    procedure SeededConflictSurfacesRowPlusMovesEffectiveBinding;
    procedure DismissingChangesNothing;
  end;

implementation

const
  ShippedCommandIds: array[0..11] of string = (
    'workbench.open', 'workbench.save', 'workbench.build',
    'workbench.run', 'workbench.stop', 'workbench.startcenter',
    'workbench.bindtoolchain', 'workbench.find', 'workbench.complete',
    'workbench.definition', 'workbench.references', 'workbench.terminal');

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

function TMainFormKeybindingsTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

procedure TMainFormKeybindingsTests.TheOverlayListsEveryShippedCommand;
var
  I: Integer;
  List: TTyListBox;
begin
  FForm.OpenKeybindings;
  List := ChildNamed('KeybindingsList') as TTyListBox;
  AssertEquals('every shipped command lists', 12, List.Items.Count);
  for I := 0 to High(ShippedCommandIds) do
    AssertTrue('the shipped command lists: ' + ShippedCommandIds[I],
      Pos(ShippedCommandIds[I], List.Items.Text) > 0);
  AssertTrue('the open default chord lists',
    Pos('Ctrl+O', List.Items.Text) > 0);
  AssertTrue('the run default chord lists',
    Pos('F9', List.Items.Text) > 0);
  AssertTrue('unbound commands list as unbound',
    Pos('unbound', List.Items.Text) > 0);
  AssertTrue('the overlay is visible',
    ChildNamed('KeybindingsHost').Visible);
end;

procedure TMainFormKeybindingsTests.SeededConflictSurfacesRowPlusMovesEffectiveBinding;
var
  Found: TTyKeybinding;
  List: TTyListBox;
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
  List := ChildNamed('KeybindingsList') as TTyListBox;
  AssertEquals('twelve commands plus one conflict list', 13,
    List.Items.Count);
  AssertTrue('the conflict row names the winner',
    Pos('workbench.quickopen', List.Items.Text) > 0);
  AssertTrue('the conflict row names shadowing',
    Pos('shadows', List.Items.Text) > 0);
  AssertTrue('the conflict row names the chord',
    Pos('Ctrl+O', List.Items.Text) > 0);
end;

procedure TMainFormKeybindingsTests.DismissingChangesNothing;
var
  CountBefore: Integer;
  Found: TTyKeybinding;
begin
  CountBefore := FForm.Keybindings.BindingCount;
  FForm.OpenKeybindings;
  FForm.InvokeKeybindingsForTest;
  AssertTrue('the overlay dismisses after invoke',
    not ChildNamed('KeybindingsHost').Visible);
  AssertEquals('invoking rebinds nothing', CountBefore,
    FForm.Keybindings.BindingCount);
  AssertTrue('the open binding survives',
    FForm.Keybindings.TryEffectiveBinding('workbench.open', '', '',
      Found));
  AssertEquals('Ctrl+O', Found.Chord);
  FForm.OpenKeybindings;
  FForm.CloseKeybindings;
  AssertEquals('closing rebinds nothing', CountBefore,
    FForm.Keybindings.BindingCount);
end;

initialization
  RegisterTest(TMainFormKeybindingsTests);

end.
