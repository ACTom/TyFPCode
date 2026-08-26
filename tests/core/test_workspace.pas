unit test_workspace;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.workspace, test_support;

type
  TWorkspaceTests = class(TTestCase)
  private
    FRoot: string;
    FWorkspace: TTyWorkspace;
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
  end;

implementation

procedure TWorkspaceTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-workspace-');
  FWorkspace := TTyWorkspace.Create;
end;

procedure TWorkspaceTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FWorkspace.Free;
  FWorkspace := nil;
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

initialization
  RegisterTest(TWorkspaceTests);

end.
