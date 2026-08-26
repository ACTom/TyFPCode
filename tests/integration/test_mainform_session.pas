unit test_mainform_session;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry,
  tyfpcode.core.settings, tyfpcode.mainform, test_support;

type
  TTySessionControlAccess = class(TControl);

  TMainFormSessionTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
    function WriteSource(const AName, AText: string): string;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OpeningAFileAdoptsItsFolderAsTheWorkspace;
    procedure TheFindBarIsHiddenUntilItIsAskedFor;
    procedure TheRecoveryOverlayIsHiddenWhenNothingWasLeftBehind;
    procedure OpeningAFileNotesItAsRecent;
    procedure TheWorkspaceIsAdoptedOnceAndDoesNotFollowLaterFiles;
  end;

implementation

procedure TMainFormSessionTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormSessionTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormSessionTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FRoot := CreateTestDirectory('tyfpcode-formsession-');
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormSessionTests.TearDown;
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
  AssertTrue('the form session temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormSessionTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FForm.FindComponent(AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

function TMainFormSessionTests.WriteSource(const AName,
  AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TMainFormSessionTests.OpeningAFileAdoptsItsFolderAsTheWorkspace;
var
  Path: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  AssertFalse('no workspace before anything is opened',
    FForm.Workspace.IsOpen);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertTrue('the workspace is now open', FForm.Workspace.IsOpen);
  AssertEquals('and it is the containing folder',
    IncludeTrailingPathDelimiter(ExpandFileName(FRoot)),
    FForm.Workspace.Root);
end;

procedure TMainFormSessionTests.
  TheWorkspaceIsAdoptedOnceAndDoesNotFollowLaterFiles;
var
  Nested, NestedPath, Path: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  Nested := IncludeTrailingPathDelimiter(FRoot) + 'nested';
  AssertTrue('create a nested folder', ForceDirectories(Nested));
  NestedPath := IncludeTrailingPathDelimiter(Nested) + 'second.pas';
  WriteTestFile(NestedPath, 'unit second;');
  AssertTrue('the first file opens', FForm.OpenDocument(Path));
  AssertTrue('the nested file opens', FForm.OpenDocument(NestedPath));
  AssertEquals('the workspace is still the first folder',
    IncludeTrailingPathDelimiter(ExpandFileName(FRoot)),
    FForm.Workspace.Root);
  AssertEquals('and both documents are open', 2,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormSessionTests.TheFindBarIsHiddenUntilItIsAskedFor;
var
  Path: string;
begin
  Path := WriteSource('first.pas', 'unit first;');
  AssertFalse('the find bar starts hidden',
    ChildNamed('FindBar').Visible);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  AssertFalse('opening a file does not show it',
    ChildNamed('FindBar').Visible);
  TTySessionControlAccess(ChildNamed('FindButton')).Click;
  AssertTrue('the find button shows it', ChildNamed('FindBar').Visible);
  TTySessionControlAccess(ChildNamed('FindButton')).Click;
  AssertFalse('and toggles it back off', ChildNamed('FindBar').Visible);
end;

procedure TMainFormSessionTests.
  TheRecoveryOverlayIsHiddenWhenNothingWasLeftBehind;
begin
  AssertFalse('a clean launch shows no recovery overlay',
    ChildNamed('RecoveryHost').Visible);
end;

procedure TMainFormSessionTests.OpeningAFileNotesItAsRecent;
var
  Path: string;
  Recent: TStringList;
begin
  Path := WriteSource('first.pas', 'unit first;');
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  Recent := FForm.Settings.RecentFiles;
  try
    AssertTrue('the opened file is remembered', Recent.Count > 0);
    AssertEquals('and it is the newest', ExpandFileName(Path), Recent[0]);
  finally
    Recent.Free;
  end;
end;

initialization
  RegisterTest(TMainFormSessionTests);

end.
