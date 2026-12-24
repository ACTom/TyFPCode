unit test_settings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.settings, test_support;

type
  TUserSettingsTests = class(TTestCase)
  private
    FRoot: string;
    FSettings: TTyUserSettings;
    function ReadDocument: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnAbsentDocumentLoadsAsUsableDefaults;
    procedure SaveCreatesTheRootDirectory;
    procedure ASavedBindingSurvivesAReload;
    procedure UnknownKeysSurviveASaveCycle;
    procedure TheSchemaKeyIsWrittenOnEverySave;
    procedure SaveLeavesNoTemporarySibling;
    procedure AnUnreadableDocumentLeavesTheObjectUsable;
    procedure ClearingTheBindingRemovesItsKey;
    procedure TheUserDataDirectoryIsAbsoluteAndProductNamed;
    procedure AWorkspaceBindingIsStoredBesideTheUserDefault;
    procedure AWorkspaceBindingSurvivesAReload;
    procedure ClearingAWorkspaceBindingRemovesOnlyItsKey;
    procedure RecentFilesAreOrderedMostRecentFirst;
    procedure ReNotingAPathMovesItToTheFrontWithoutDuplicating;
    procedure RecentFilesAreCappedAtTheLimit;
    procedure TheSettingsDocumentIsNotARecentFile;
    procedure LayoutKeysSurviveAReload;
    procedure AnUnknownLayoutPageSurvivesTheFile;
    procedure CorruptLayoutBooleansReadAsDefaults;
    procedure ToolWindowLayoutDefaultsEmpty;
    procedure ToolWindowLayoutRoundTripsOpaqueString;
    procedure TheStoredThemeSurvivesARestart;
    procedure WhatAProjectIsBuiltForSurvivesARestart;
    procedure SavingKeepsWhatAnotherWindowWrote;
    procedure ChangesOfTheFileAreTaken;
    procedure ChangesFoundWhileSavingAreTold;
    procedure AFileThatIsHeldIsReadLater;
  end;

implementation

const
  SampleToolchainId = 'fpc-0123456789abcdef';

procedure TUserSettingsTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-settings-');
  FSettings := TTyUserSettings.Create(FRoot);
end;

procedure TUserSettingsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FSettings.Free;
  FSettings := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the settings temp directory is removed: ' + FailedPath,
    Removed);
end;

function TUserSettingsTests.ReadDocument: string;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    if FileExists(FSettings.Path) then
      Lines.LoadFromFile(FSettings.Path);
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

procedure TUserSettingsTests.AnAbsentDocumentLoadsAsUsableDefaults;
begin
  AssertTrue('an absent document is not a failure', FSettings.Load);
  AssertEquals('no failure is reported', '', FSettings.LoadFailure);
  AssertEquals('no toolchain is bound yet', '',
    FSettings.DefaultToolchainId);
  AssertEquals('the document sits under the given root',
    IncludeTrailingPathDelimiter(FRoot) + UserSettingsFileName,
    FSettings.Path);
end;

procedure TUserSettingsTests.SaveCreatesTheRootDirectory;
var
  Nested: TTyUserSettings;
  NestedRoot: string;
begin
  NestedRoot := IncludeTrailingPathDelimiter(FRoot) + 'profile\default';
  Nested := TTyUserSettings.Create(NestedRoot);
  try
    Nested.Load;
    Nested.DefaultToolchainId := SampleToolchainId;
    Nested.Save;
    AssertTrue('saving creates the directory it needs',
      FileExists(Nested.Path));
  finally
    Nested.Free;
  end;
end;

procedure TUserSettingsTests.ASavedBindingSurvivesAReload;
var
  Reloaded: TTyUserSettings;
begin
  FSettings.Load;
  FSettings.DefaultToolchainId := SampleToolchainId;
  FSettings.Save;
  Reloaded := TTyUserSettings.Create(FRoot);
  try
    AssertTrue('a written document reloads', Reloaded.Load);
    AssertEquals('the binding survives a reload', SampleToolchainId,
      Reloaded.DefaultToolchainId);
  finally
    Reloaded.Free;
  end;
end;

procedure TUserSettingsTests.TheStoredThemeSurvivesARestart;
var
  Reloaded: TTyUserSettings;
begin
  FSettings.Load;
  AssertEquals('no theme is stored by default', '', FSettings.Theme);
  FSettings.Theme := 'light';
  FSettings.Save;
  Reloaded := TTyUserSettings.Create(FRoot);
  try
    AssertTrue('a written document reloads', Reloaded.Load);
    AssertEquals('the theme survives a restart', 'light', Reloaded.Theme);
  finally
    Reloaded.Free;
  end;
end;

procedure TUserSettingsTests.UnknownKeysSurviveASaveCycle;
var
  Reloaded: TTyUserSettings;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) + UserSettingsFileName,
    'schema=1'#13#10'a-later-version-key=keep me'#13#10);
  AssertTrue('the document loads', FSettings.Load);
  FSettings.DefaultToolchainId := SampleToolchainId;
  FSettings.Save;
  AssertTrue('an unknown key is preserved',
    Pos('a-later-version-key=keep me', ReadDocument) > 0);
  Reloaded := TTyUserSettings.Create(FRoot);
  try
    Reloaded.Load;
    AssertEquals('the known key is written beside it', SampleToolchainId,
      Reloaded.DefaultToolchainId);
  finally
    Reloaded.Free;
  end;
end;

procedure TUserSettingsTests.TheSchemaKeyIsWrittenOnEverySave;
begin
  FSettings.Load;
  FSettings.Save;
  AssertTrue('every saved document names its schema',
    Pos(UserSettingsSchemaKey + '=' + UserSettingsSchemaValue,
    ReadDocument) > 0);
end;

procedure TUserSettingsTests.SaveLeavesNoTemporarySibling;
var
  Siblings: TSearchRec;
begin
  FSettings.Load;
  FSettings.DefaultToolchainId := SampleToolchainId;
  FSettings.Save;
  FSettings.Save;
  AssertFalse('an atomic save leaves no sibling temporary',
    FindFirst(IncludeTrailingPathDelimiter(FRoot) + '*.new', faAnyFile,
    Siblings) = 0);
  FindClose(Siblings);
end;

procedure TUserSettingsTests.AnUnreadableDocumentLeavesTheObjectUsable;
var
  Lock: TFileStream;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) + UserSettingsFileName,
    'schema=1'#13#10'default-toolchain-id=fpc-locked'#13#10);
  Lock := TFileStream.Create(FSettings.Path, fmOpenRead or fmShareExclusive);
  try
    AssertFalse('an unreadable document reports failure', FSettings.Load);
    AssertTrue('the failure is explained rather than raised',
      FSettings.LoadFailure <> '');
    AssertEquals('the object stays usable with defaults', '',
      FSettings.DefaultToolchainId);
  finally
    Lock.Free;
  end;
end;

procedure TUserSettingsTests.ClearingTheBindingRemovesItsKey;
begin
  FSettings.Load;
  FSettings.DefaultToolchainId := SampleToolchainId;
  FSettings.Save;
  FSettings.DefaultToolchainId := '';
  FSettings.Save;
  AssertEquals('clearing the binding empties it', '',
    FSettings.DefaultToolchainId);
  AssertEquals('a cleared binding writes no key', 0,
    Pos(UserSettingsDefaultToolchainKey, ReadDocument));
end;

procedure TUserSettingsTests.TheUserDataDirectoryIsAbsoluteAndProductNamed;
var
  Directory: string;
begin
  Directory := TyFPCodeUserDataDirectory;
  AssertTrue('the user data directory is absolute',
    ExpandFileName(Directory) = Directory);
  AssertTrue('the user data directory is product named: ' + Directory,
    Pos('tyfpcode', LowerCase(Directory)) > 0);
  AssertEquals('the user data directory ends in a path delimiter',
    IncludeTrailingPathDelimiter(Directory), Directory);
end;

procedure TUserSettingsTests.AWorkspaceBindingIsStoredBesideTheUserDefault;
begin
  FSettings.Load;
  FSettings.DefaultToolchainId := SampleToolchainId;
  FSettings.WorkspaceDefaultToolchainId['ws-aaaa'] := 'fpc-workspace';
  FSettings.Save;
  AssertTrue('the user default is written',
    Pos(UserSettingsDefaultToolchainKey + '=' + SampleToolchainId,
    ReadDocument) > 0);
  AssertTrue('the workspace binding is written beside it',
    Pos('workspace.ws-aaaa.default-toolchain-id=fpc-workspace',
    ReadDocument) > 0);
end;

procedure TUserSettingsTests.AWorkspaceBindingSurvivesAReload;
var
  Reloaded: TTyUserSettings;
begin
  FSettings.Load;
  FSettings.WorkspaceDefaultToolchainId['ws-aaaa'] := 'fpc-workspace';
  FSettings.Save;
  Reloaded := TTyUserSettings.Create(FRoot);
  try
    AssertTrue('the document reloads', Reloaded.Load);
    AssertEquals('the workspace binding survives', 'fpc-workspace',
      Reloaded.WorkspaceDefaultToolchainId['ws-aaaa']);
    AssertEquals('an unbound workspace reads as empty', '',
      Reloaded.WorkspaceDefaultToolchainId['ws-bbbb']);
  finally
    Reloaded.Free;
  end;
end;

procedure TUserSettingsTests.ClearingAWorkspaceBindingRemovesOnlyItsKey;
begin
  FSettings.Load;
  FSettings.DefaultToolchainId := SampleToolchainId;
  FSettings.WorkspaceDefaultToolchainId['ws-aaaa'] := 'fpc-workspace';
  FSettings.Save;
  FSettings.WorkspaceDefaultToolchainId['ws-aaaa'] := '';
  FSettings.Save;
  AssertEquals('the workspace key is gone', 0,
    Pos('workspace.ws-aaaa', ReadDocument));
  AssertTrue('the user default is untouched',
    Pos(UserSettingsDefaultToolchainKey + '=' + SampleToolchainId,
    ReadDocument) > 0);
end;


procedure TUserSettingsTests.RecentFilesAreOrderedMostRecentFirst;
var
  Recent: TStringList;
begin
  FSettings.Load;
  FSettings.NoteRecentFile('C:\a\first.pas');
  FSettings.NoteRecentFile('C:\a\second.pas');
  Recent := FSettings.RecentFiles;
  try
    AssertEquals('both paths are remembered', 2, Recent.Count);
    AssertEquals('the newest is first', 'C:\a\second.pas', Recent[0]);
    AssertEquals('the older follows', 'C:\a\first.pas', Recent[1]);
  finally
    Recent.Free;
  end;
end;

procedure TUserSettingsTests.ReNotingAPathMovesItToTheFrontWithoutDuplicating;
var
  Recent: TStringList;
begin
  FSettings.Load;
  FSettings.NoteRecentFile('C:\a\first.pas');
  FSettings.NoteRecentFile('C:\a\second.pas');
  FSettings.NoteRecentFile('C:\a\first.pas');
  Recent := FSettings.RecentFiles;
  try
    AssertEquals('re-noting adds no duplicate', 2, Recent.Count);
    AssertEquals('the re-noted path is first', 'C:\a\first.pas', Recent[0]);
  finally
    Recent.Free;
  end;
end;

procedure TUserSettingsTests.TheSettingsDocumentIsNotARecentFile;
var
  Recent: TStringList;
begin
  FSettings.Load;
  FSettings.NoteRecentFile(FSettings.Path);
  Recent := FSettings.RecentFiles;
  try
    AssertEquals('reading the settings does not rewrite them', 0,
      Recent.Count);
  finally
    Recent.Free;
  end;
end;

procedure TUserSettingsTests.RecentFilesAreCappedAtTheLimit;
var
  I: Integer;
  Recent: TStringList;
begin
  FSettings.Load;
  for I := 1 to UserSettingsRecentLimit + 4 do
    FSettings.NoteRecentFile(Format('C:\a\file%d.pas', [I]));
  Recent := FSettings.RecentFiles;
  try
    AssertEquals('the list is capped', UserSettingsRecentLimit,
      Recent.Count);
    AssertEquals('the newest survives',
      Format('C:\a\file%d.pas', [UserSettingsRecentLimit + 4]), Recent[0]);
    AssertEquals('the oldest was dropped',
      Format('C:\a\file%d.pas', [5]), Recent[Recent.Count - 1]);
  finally
    Recent.Free;
  end;
end;

procedure TUserSettingsTests.LayoutKeysSurviveAReload;
var
  Reloaded: TTyUserSettings;
begin
  FSettings.Load;
  AssertEquals('the bottom page defaults to output',
    UserSettingsLayoutBottomPageDefault, FSettings.LayoutBottomPage);
  AssertFalse('the shelf defaults to visible',
    FSettings.LayoutBottomCollapsed);
  AssertFalse('the navigator defaults to open',
    FSettings.LayoutLeftCollapsed);
  AssertFalse('the side search defaults to open',
    FSettings.LayoutRightCollapsed);
  FSettings.LayoutBottomPage := 'terminal';
  FSettings.LayoutBottomCollapsed := True;
  FSettings.LayoutLeftCollapsed := True;
  FSettings.LayoutRightCollapsed := False;
  FSettings.Save;
  Reloaded := TTyUserSettings.Create(FRoot);
  try
    AssertTrue('the document reloads', Reloaded.Load);
    AssertEquals('the bottom page survives a reload', 'terminal',
      Reloaded.LayoutBottomPage);
    AssertTrue('the bottom collapsed flag survives a reload',
      Reloaded.LayoutBottomCollapsed);
    AssertTrue('the left collapsed flag survives a reload',
      Reloaded.LayoutLeftCollapsed);
    AssertFalse('an open sidebar survives a reload',
      Reloaded.LayoutRightCollapsed);
  finally
    Reloaded.Free;
  end;
end;

procedure TUserSettingsTests.AnUnknownLayoutPageSurvivesTheFile;
var
  Reloaded: TTyUserSettings;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) + UserSettingsFileName,
    'schema=1'#13#10'layout.bottom-page=from-the-future'#13#10);
  AssertTrue('the document loads', FSettings.Load);
  AssertEquals('the unknown page is stored without validation',
    'from-the-future', FSettings.LayoutBottomPage);
  FSettings.Save;
  AssertTrue('the unknown page survives a save cycle',
    Pos('layout.bottom-page=from-the-future', ReadDocument) > 0);
  Reloaded := TTyUserSettings.Create(FRoot);
  try
    AssertTrue('the document reloads', Reloaded.Load);
    AssertEquals('the unknown page survives a reload', 'from-the-future',
      Reloaded.LayoutBottomPage);
  finally
    Reloaded.Free;
  end;
end;

procedure TUserSettingsTests.CorruptLayoutBooleansReadAsDefaults;
begin
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) + UserSettingsFileName,
    'schema=1'#13#10'layout.bottom-collapsed=maybe'#13#10 +
    'layout.left-collapsed=True'#13#10'layout.right-collapsed='#13#10);
  AssertTrue('the document loads', FSettings.Load);
  AssertFalse('a corrupt bottom flag reads as visible',
    FSettings.LayoutBottomCollapsed);
  AssertFalse('an uppercase True reads as default',
    FSettings.LayoutLeftCollapsed);
  AssertFalse('an empty flag reads as default',
    FSettings.LayoutRightCollapsed);
  WriteTestFile(IncludeTrailingPathDelimiter(FRoot) + UserSettingsFileName,
    'schema=1'#13#10'layout.bottom-collapsed=true'#13#10 +
    'layout.left-collapsed=0'#13#10'layout.right-collapsed=false'#13#10);
  AssertTrue('the document reloads', FSettings.Load);
  AssertTrue('lowercase true reads as collapsed',
    FSettings.LayoutBottomCollapsed);
  AssertFalse('zero reads as open', FSettings.LayoutLeftCollapsed);
  AssertFalse('lowercase false reads as open',
    FSettings.LayoutRightCollapsed);
end;

procedure TUserSettingsTests.ToolWindowLayoutDefaultsEmpty;
begin
  FSettings.Load;
  AssertEquals('a fresh tool window layout is empty', '',
    FSettings.ToolWindowLayout);
end;

procedure TUserSettingsTests.ToolWindowLayoutRoundTripsOpaqueString;
var
  Reloaded: TTyUserSettings;
begin
  FSettings.Load;
  FSettings.ToolWindowLayout := 'TYTOOLLAYOUT/1|bar=bottom|a=b|c';
  FSettings.Save;
  Reloaded := TTyUserSettings.Create(FRoot);
  try
    AssertTrue('the document reloads', Reloaded.Load);
    AssertEquals('the tool window layout survives a reload',
      'TYTOOLLAYOUT/1|bar=bottom|a=b|c', Reloaded.ToolWindowLayout);
  finally
    Reloaded.Free;
  end;
end;

procedure TUserSettingsTests.WhatAProjectIsBuiltForSurvivesARestart;
var
  Settings: TTyUserSettings;
begin
  Settings := TTyUserSettings.Create(FRoot);
  try
    AssertEquals('nothing is chosen at first', '',
      Settings.ProjectChoice['D:\Work\Demo.lpi']);
    Settings.ProjectChoice['D:\Work\Demo.lpi'] := 'Release|aarch64-linux';
    Settings.ProjectChoice['D:\Work\a=b.lpi'] := '|i386-win32';
    Settings.ProjectsFolder := 'D:\Work';
    Settings.CrossCompilers := 'D:\up\fpc.exe;E:\fpc.exe';
    Settings.Save;
  finally
    Settings.Free;
  end;
  Settings := TTyUserSettings.Create(FRoot);
  try
    AssertTrue(Settings.Load);
    AssertEquals('a path is the same in any case', 'Release|aarch64-linux',
      Settings.ProjectChoice['d:\work\DEMO.lpi']);
    AssertEquals('whatever is in it', '|i386-win32',
      Settings.ProjectChoice['D:\Work\a=b.lpi']);
    AssertEquals('D:\Work', Settings.ProjectsFolder);
    AssertEquals('D:\up\fpc.exe;E:\fpc.exe', Settings.CrossCompilers);
  finally
    Settings.Free;
  end;
end;

procedure TUserSettingsTests.SavingKeepsWhatAnotherWindowWrote;
var
  Other: TTyUserSettings;
begin
  FSettings.Values['a'] := '1';
  FSettings.Values['b'] := '1';
  FSettings.Values['c'] := '1';
  FSettings.Save;
  Other := TTyUserSettings.Create(FRoot);
  try
    Other.Load;
    Other.Values['a'] := '2';
    Other.Values['b'] := '';
    Other.Values['d'] := '2';
    Other.Save;
    FSettings.Values['c'] := '3';
    FSettings.Save;
    Other.Load;
    AssertEquals('changed there', '2', Other.Values['a']);
    AssertEquals('taken out there', '', Other.Values['b']);
    AssertEquals('changed here', '3', Other.Values['c']);
    AssertEquals('added there', '2', Other.Values['d']);
    AssertEquals('and known here', '2', FSettings.Values['a']);
  finally
    Other.Free;
  end;
end;

procedure TUserSettingsTests.ChangesFoundWhileSavingAreTold;
var
  Changed: TStringArray;
begin
  FSettings.Values['a'] := '1';
  FSettings.Save;
  WriteTestFile(FSettings.Path, 'schema=1'#10'a=22'#10);
  FSettings.Values['e'] := '5';
  FSettings.Save;
  AssertTrue('the change met while saving is told',
    FSettings.TakeChanges(Changed));
  AssertEquals('a', string.Join(',', Changed));
  AssertEquals('22', FSettings.Values['a']);
  AssertFalse('once', FSettings.TakeChanges(Changed));
end;

procedure TUserSettingsTests.AFileThatIsHeldIsReadLater;
var
  Changed: TStringArray;
  Holder: TFileStream;
begin
  FSettings.Values['a'] := '1';
  FSettings.Save;
  WriteTestFile(FSettings.Path, 'schema=1'#10'a=22'#10);
  Holder := TFileStream.Create(FSettings.Path,
    fmOpenReadWrite or fmShareExclusive);
  try
    AssertFalse('it cannot be read now', FSettings.TakeChanges(Changed));
  finally
    Holder.Free;
  end;
  AssertTrue('it is read when it can be', FSettings.TakeChanges(Changed));
  AssertEquals('22', FSettings.Values['a']);
end;

procedure TUserSettingsTests.ChangesOfTheFileAreTaken;
var
  Changed: TStringArray;
begin
  FSettings.Values['a'] := '1';
  FSettings.Values['b'] := '1';
  FSettings.Save;
  AssertFalse('nothing changed', FSettings.TakeChanges(Changed));
  WriteTestFile(FSettings.Path, 'schema=1'#10'; by hand'#10'a=22'#10'c=3'#10);
  FSettings.Values['e'] := '5';
  AssertTrue('the file did', FSettings.TakeChanges(Changed));
  AssertEquals('each change is named', 'a,b,c', string.Join(',', Changed));
  AssertEquals('22', FSettings.Values['a']);
  AssertEquals('', FSettings.Values['b']);
  AssertEquals('what is not saved yet stays', '5', FSettings.Values['e']);
  AssertFalse('once', FSettings.TakeChanges(Changed));
  FSettings.Save;
  AssertTrue('a line of the user stays', Pos('; by hand', ReadDocument) > 0);
  AssertTrue(Pos('e=5', ReadDocument) > 0);
end;

initialization
  RegisterTest(TUserSettingsTests);

end.
