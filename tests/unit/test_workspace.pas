unit test_workspace;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.documentstore, tyfpcode.core.session,
  tyfpcode.core.workspace, test_support;

type
  TWorkspaceTests = class(TTestCase)
  private
    FRoot: string;
    FStateDirectories: TStringList;
    FWorkspace: TTyWorkspace;
    procedure SaveSessionListing(const AFolder, AFilePath: string;
      AAge: TDateTime);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ANewWorkspaceIsNotOpen;
    procedure OpeningAFolderYieldsARootAnIdAndAStateDirectory;
    procedure TheIdIsStableAcrossInstances;
    procedure TheIdIgnoresCaseAndATrailingDelimiter;
    procedure TwoDifferentFoldersGetDifferentIds;
    procedure OpeningForAFileUsesItsContainingDirectory;
    procedure TheDisplayNameIsTheFolderName;
    procedure OpeningAMissingFolderReportsFailureAndStaysClosed;
    procedure ClosingReturnsToTheUnopenedState;
    procedure AFileJoinsTheWorkspaceWhoseSessionLastListedIt;
  end;

implementation

procedure TWorkspaceTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-workspace-');
  FWorkspace := TTyWorkspace.Create;
  FStateDirectories := TStringList.Create;
end;

procedure TWorkspaceTests.TearDown;
var
  FailedPath: string;
  Index: Integer;
  Removed: Boolean;
begin
  FWorkspace.Free;
  FWorkspace := nil;
  for Index := 0 to FStateDirectories.Count - 1 do
    RemoveTestTree(FStateDirectories[Index],
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  FStateDirectories.Free;
  FStateDirectories := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the workspace temp directory is removed: ' + FailedPath,
    Removed);
end;

procedure TWorkspaceTests.ANewWorkspaceIsNotOpen;
begin
  AssertFalse('a new workspace is not open', FWorkspace.IsOpen);
  AssertEquals('a closed workspace has no root', '', FWorkspace.Root);
  AssertEquals('a closed workspace has no id', '', FWorkspace.Id);
  AssertEquals('a closed workspace has no state directory', '',
    FWorkspace.StateDirectory);
end;

procedure TWorkspaceTests.OpeningAFolderYieldsARootAnIdAndAStateDirectory;
begin
  AssertTrue('an existing folder opens', FWorkspace.OpenFolder(FRoot));
  AssertTrue('the workspace is open', FWorkspace.IsOpen);
  AssertEquals('the root is the folder, delimiter-terminated',
    IncludeTrailingPathDelimiter(ExpandFileName(FRoot)), FWorkspace.Root);
  AssertEquals('the id carries the readable prefix', 1,
    Pos(WorkspaceIdPrefix, FWorkspace.Id));
  AssertEquals('the id carries a sixteen digit hash',
    Length(WorkspaceIdPrefix) + 16, Length(FWorkspace.Id));
  AssertTrue('the state directory is under the user data directory',
    Pos(LowerCase(WorkspaceStateFolderName),
    LowerCase(FWorkspace.StateDirectory)) > 0);
  AssertTrue('the state directory is keyed by the id',
    Pos(FWorkspace.Id, FWorkspace.StateDirectory) > 0);
  AssertEquals('the state directory ends in a path delimiter',
    IncludeTrailingPathDelimiter(FWorkspace.StateDirectory),
    FWorkspace.StateDirectory);
end;

procedure TWorkspaceTests.TheIdIsStableAcrossInstances;
var
  Second: TTyWorkspace;
begin
  AssertTrue('the folder opens', FWorkspace.OpenFolder(FRoot));
  Second := TTyWorkspace.Create;
  try
    AssertTrue('the same folder opens again', Second.OpenFolder(FRoot));
    AssertEquals('the same folder yields the same id', FWorkspace.Id,
      Second.Id);
    AssertEquals('and the same state directory', FWorkspace.StateDirectory,
      Second.StateDirectory);
  finally
    Second.Free;
  end;
end;

procedure TWorkspaceTests.TheIdIgnoresCaseAndATrailingDelimiter;
var
  Second: TTyWorkspace;
begin
  AssertTrue('the folder opens', FWorkspace.OpenFolder(FRoot));
  Second := TTyWorkspace.Create;
  try
    AssertTrue('the same folder opens in a different shape',
      Second.OpenFolder(UpperCase(IncludeTrailingPathDelimiter(FRoot))));
    AssertEquals('case and a trailing delimiter do not change the id',
      FWorkspace.Id, Second.Id);
  finally
    Second.Free;
  end;
end;

procedure TWorkspaceTests.TwoDifferentFoldersGetDifferentIds;
var
  Nested: string;
  Second: TTyWorkspace;
begin
  Nested := IncludeTrailingPathDelimiter(FRoot) + 'nested';
  AssertTrue('create a second folder', ForceDirectories(Nested));
  AssertTrue('the first folder opens', FWorkspace.OpenFolder(FRoot));
  Second := TTyWorkspace.Create;
  try
    AssertTrue('the second folder opens', Second.OpenFolder(Nested));
    AssertFalse('different folders get different ids',
      FWorkspace.Id = Second.Id);
  finally
    Second.Free;
  end;
end;

procedure TWorkspaceTests.OpeningForAFileUsesItsContainingDirectory;
var
  FilePath: string;
  Second: TTyWorkspace;
begin
  FilePath := IncludeTrailingPathDelimiter(FRoot) + 'first.pas';
  WriteTestFile(FilePath, 'unit first;');
  AssertTrue('opening for a file succeeds',
    FWorkspace.OpenForFile(FilePath));
  Second := TTyWorkspace.Create;
  try
    AssertTrue('opening the folder directly succeeds',
      Second.OpenFolder(FRoot));
    AssertEquals('a file and its folder yield one workspace',
      Second.Id, FWorkspace.Id);
  finally
    Second.Free;
  end;
end;

procedure TWorkspaceTests.TheDisplayNameIsTheFolderName;
var
  Named: string;
  Second: TTyWorkspace;
begin
  Named := IncludeTrailingPathDelimiter(FRoot) + 'my project';
  AssertTrue('create a named folder', ForceDirectories(Named));
  Second := TTyWorkspace.Create;
  try
    AssertTrue('the named folder opens', Second.OpenFolder(Named));
    AssertEquals('the display name is the leaf folder name', 'my project',
      Second.DisplayName);
  finally
    Second.Free;
  end;
end;

procedure TWorkspaceTests.OpeningAMissingFolderReportsFailureAndStaysClosed;
begin
  AssertFalse('a missing folder does not open',
    FWorkspace.OpenFolder(IncludeTrailingPathDelimiter(FRoot) + 'absent'));
  AssertFalse('a failed open leaves the workspace closed',
    FWorkspace.IsOpen);
  AssertEquals('a failed open leaves no root', '', FWorkspace.Root);
  AssertFalse('opening for a missing file does not open',
    FWorkspace.OpenForFile(
    IncludeTrailingPathDelimiter(FRoot) + 'absent' + PathDelim + 'thing.pas'));
  AssertFalse('and still leaves it closed', FWorkspace.IsOpen);
end;

procedure TWorkspaceTests.ClosingReturnsToTheUnopenedState;
begin
  AssertTrue('the folder opens', FWorkspace.OpenFolder(FRoot));
  FWorkspace.Close;
  AssertFalse('a closed workspace is not open', FWorkspace.IsOpen);
  AssertEquals('a closed workspace has no root', '', FWorkspace.Root);
  AssertEquals('a closed workspace has no id', '', FWorkspace.Id);
end;

procedure TWorkspaceTests.SaveSessionListing(const AFolder,
  AFilePath: string; AAge: TDateTime);
var
  Listed: TTyDocumentStore;
  Owner: TTyWorkspace;
  Saved: TTySession;
begin
  Owner := TTyWorkspace.Create;
  Listed := TTyDocumentStore.Create;
  try
    AssertTrue('the listing folder opens', Owner.OpenFolder(AFolder));
    FStateDirectories.Add(Owner.StateDirectory);
    Saved := TTySession.Create(Owner.StateDirectory);
    try
      if AFilePath <> '' then
        Listed.Open(AFilePath);
      Saved.Capture(Listed);
      Saved.CaptureProject(AFolder + 'first.lpi', nil);
      Saved.Save;
      AssertEquals('the session is dated', 0,
        FileSetDate(Saved.StatePath, DateTimeToFileDate(AAge)));
    finally
      Saved.Free;
    end;
  finally
    Listed.Free;
    Owner.Free;
  end;
end;

procedure TWorkspaceTests.AFileJoinsTheWorkspaceWhoseSessionLastListedIt;
var
  FilePath, Inner, Outer: string;
begin
  Outer := IncludeTrailingPathDelimiter(ExpandFileName(FRoot));
  Inner := Outer + 'ide' + PathDelim;
  AssertTrue('create the inner folder', ForceDirectories(Inner));
  FilePath := Inner + 'first.pas';
  WriteTestFile(FilePath, 'unit first;');
  SaveSessionListing(Outer, '', Now);
  AssertTrue('opening for the file succeeds',
    FWorkspace.OpenForFile(FilePath));
  AssertEquals('a session above that holds only a project takes no file',
    Inner, FWorkspace.Root);
  SaveSessionListing(Outer, FilePath, Now - 1 / 24);
  AssertTrue('opening for the file again succeeds',
    FWorkspace.OpenForFile(FilePath));
  AssertEquals('a file joins the workspace above whose session lists it',
    Outer, FWorkspace.Root);
  SaveSessionListing(Inner, FilePath, Now - 2 / 24);
  AssertTrue('opening for the file a third time succeeds',
    FWorkspace.OpenForFile(FilePath));
  AssertEquals('of two sessions that list it the later one wins',
    Outer, FWorkspace.Root);
  SaveSessionListing(Inner, FilePath, Now);
  AssertTrue('opening for the file a fourth time succeeds',
    FWorkspace.OpenForFile(FilePath));
  AssertEquals('so its own folder wins once its session is the later',
    Inner, FWorkspace.Root);
end;

initialization
  RegisterTest(TWorkspaceTests);

end.
