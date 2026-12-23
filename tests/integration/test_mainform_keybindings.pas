unit test_mainform_keybindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.preferences, tyfpcode.core.settings,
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
    function KeyOf(const AId: string): string;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheKeyboardPageListsEveryCommand;
    procedure AKeyThatWasTakenIsGoneFromItsOwner;
    procedure TheCommandCenterOpensTheKeyboardPage;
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

function TMainFormKeybindingsTests.KeyOf(const AId: string): string;
var
  Index: Integer;
begin
  for Index := 0 to High(FForm.KeyboardFrame.Ids) do
    if FForm.KeyboardFrame.Ids[Index] = AId then
      Exit(FForm.KeyboardFrame.CommandsList.Items[Index].SubItems[0]);
  Result := 'not listed';
end;

procedure TMainFormKeybindingsTests.TheKeyboardPageListsEveryCommand;
var
  Index: Integer;
begin
  FForm.OpenKeybindings;
  AssertEquals('every command lists', Length(WorkbenchCommands),
    Length(FForm.KeyboardFrame.Ids));
  for Index := 0 to High(WorkbenchCommands) do
    AssertEquals('in the order of the menus', WorkbenchCommands[Index].Id,
      FForm.KeyboardFrame.Ids[Index]);
  AssertEquals('Ctrl+O', KeyOf('workbench.open'));
  AssertEquals('F8', KeyOf('workbench.debug.stepover'));
  AssertEquals('Shift+F9', KeyOf('workbench.debug.start'));
  AssertEquals('one without a key', '', KeyOf('workbench.buildall'));
end;

procedure TMainFormKeybindingsTests.AKeyThatWasTakenIsGoneFromItsOwner;
begin
  FForm.RegisterKeybindingForTest('workbench.rebuild', 'Ctrl+S', '',
    '', 10, 'user');
  FForm.OpenKeybindings;
  AssertEquals('the one that comes first', 'Ctrl+S',
    KeyOf('workbench.rebuild'));
  AssertEquals('Save has none left', '', KeyOf('workbench.save'));
end;

procedure TMainFormKeybindingsTests.TheCommandCenterOpensTheKeyboardPage;
begin
  FForm.FilterCommandCenter(CommandTitleKeybindings);
  FForm.InvokeQuickPickItemForTest('workbench.keybindings');
  AssertEquals('the Command Center opens the page', PageKeyboard,
    FForm.SettingsFrame.Page);
  AssertTrue('and shows it', FForm.KeyboardFrame.Visible);
end;

initialization
  RegisterTest(TMainFormKeybindingsTests);

end.
