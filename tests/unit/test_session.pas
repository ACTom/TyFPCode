unit test_session;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.core.session, tyfpcode.core.workspace, test_support;

type
  TSessionTests = class(TTestCase)
  private
    FRoot: string;
    FStore: TTyDocumentStore;
    FWorkspace: TTyWorkspace;
    function WriteSource(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnAbsentSessionRestoresNothingAndIsNotAFailure;
    procedure CapturedPathsAndActiveIndexSurviveARestart;
    procedure RestoreDropsAPathThatNoLongerExistsAndReportsIt;
    procedure RestoreReportsNothingWhenEveryPathStillExists;
    procedure AnEmptyStoreCapturesAnEmptySession;
    procedure TwoWorkspacesKeepSeparateSessions;
    procedure ADroppedPathBeforeTheActiveOneStillActivatesIt;
    procedure TheProjectAndItsGroupsSurviveARestart;
    procedure ASessionSavedBeforeProjectsWereNamedNamesNone;
  end;

implementation

const
  FirstText = 'unit first;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10;
  SecondText = 'unit second;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10;

procedure TSessionTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-session-');
  FWorkspace := TTyWorkspace.Create;
  FWorkspace.OpenFolder(FRoot);
  FStore := TTyDocumentStore.Create;
end;

procedure TSessionTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FStore.Free;
  FStore := nil;
  if FWorkspace.StateDirectory <> '' then
    RemoveTestTree(FWorkspace.StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  FWorkspace.Free;
  FWorkspace := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the session temp directory is removed: ' + FailedPath,
    Removed);
end;

function TSessionTests.WriteSource(const AName, AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TSessionTests.AnAbsentSessionRestoresNothingAndIsNotAFailure;
var
  Dropped: TStringList;
  Session: TTySession;
begin
  Session := TTySession.Create(FWorkspace.StateDirectory);
  Dropped := TStringList.Create;
  try
    AssertTrue('an absent session loads', Session.Load);
    AssertEquals('an absent session names no paths', 0, Session.Count);
    AssertEquals('restoring an absent session opens nothing', 0,
      Session.Restore(FStore, Dropped));
    AssertEquals('and drops nothing', 0, Dropped.Count);
    AssertEquals('the store is untouched', 0, FStore.Count);
  finally
    Dropped.Free;
    Session.Free;
  end;
end;

procedure TSessionTests.CapturedPathsAndActiveIndexSurviveARestart;
var
  Dropped: TStringList;
  FirstPath, SecondPath: string;
  Reloaded, Session: TTySession;
  Restored: TTyDocumentStore;
begin
  FirstPath := WriteSource('first.pas', FirstText);
  SecondPath := WriteSource('second.pas', SecondText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  FStore.Activate(0);
  Session := TTySession.Create(FWorkspace.StateDirectory);
  try
    Session.Capture(FStore);
    Session.Save;
  finally
    Session.Free;
  end;
  Reloaded := TTySession.Create(FWorkspace.StateDirectory);
  Restored := TTyDocumentStore.Create;
  Dropped := TStringList.Create;
  try
    AssertTrue('the saved session loads', Reloaded.Load);
    AssertEquals('both paths were captured', 2, Reloaded.Count);
    AssertEquals('the active index was captured', 0, Reloaded.ActiveIndex);
    AssertEquals('both documents reopen', 2,
      Reloaded.Restore(Restored, Dropped));
    AssertEquals('nothing was dropped', 0, Dropped.Count);
    AssertEquals('the active document is the captured one',
      ExpandFileName(FirstPath), Restored.Active.Path);
    AssertEquals('and the order is preserved',
      ExpandFileName(SecondPath), Restored[1].Path);
  finally
    Dropped.Free;
    Restored.Free;
    Reloaded.Free;
  end;
end;

procedure TSessionTests.RestoreDropsAPathThatNoLongerExistsAndReportsIt;
var
  Dropped: TStringList;
  FirstPath, SecondPath: string;
  Reloaded, Session: TTySession;
  Restored: TTyDocumentStore;
begin
  FirstPath := WriteSource('first.pas', FirstText);
  SecondPath := WriteSource('second.pas', SecondText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  Session := TTySession.Create(FWorkspace.StateDirectory);
  try
    Session.Capture(FStore);
    Session.Save;
  finally
    Session.Free;
  end;
  AssertTrue('remove one file behind the session',
    SysUtils.DeleteFile(SecondPath));
  Reloaded := TTySession.Create(FWorkspace.StateDirectory);
  Restored := TTyDocumentStore.Create;
  Dropped := TStringList.Create;
  try
    AssertTrue('the session loads', Reloaded.Load);
    AssertEquals('only the surviving document reopens', 1,
      Reloaded.Restore(Restored, Dropped));
    AssertEquals('the missing path is reported once', 1, Dropped.Count);
    AssertEquals('and it is named', ExpandFileName(SecondPath),
      Dropped[0]);
    AssertEquals('the surviving document is open', 1, Restored.Count);
    AssertEquals('and it is the right one', ExpandFileName(FirstPath),
      Restored[0].Path);
  finally
    Dropped.Free;
    Restored.Free;
    Reloaded.Free;
  end;
end;

procedure TSessionTests.RestoreReportsNothingWhenEveryPathStillExists;
var
  Dropped: TStringList;
  Path: string;
  Reloaded, Session: TTySession;
  Restored: TTyDocumentStore;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  Session := TTySession.Create(FWorkspace.StateDirectory);
  try
    Session.Capture(FStore);
    Session.Save;
  finally
    Session.Free;
  end;
  Reloaded := TTySession.Create(FWorkspace.StateDirectory);
  Restored := TTyDocumentStore.Create;
  Dropped := TStringList.Create;
  try
    Reloaded.Load;
    AssertEquals('the document reopens', 1,
      Reloaded.Restore(Restored, Dropped));
    AssertEquals('a clean restore reports nothing', 0, Dropped.Count);
  finally
    Dropped.Free;
    Restored.Free;
    Reloaded.Free;
  end;
end;

procedure TSessionTests.AnEmptyStoreCapturesAnEmptySession;
var
  Reloaded, Session: TTySession;
begin
  Session := TTySession.Create(FWorkspace.StateDirectory);
  try
    Session.Capture(FStore);
    Session.Save;
  finally
    Session.Free;
  end;
  Reloaded := TTySession.Create(FWorkspace.StateDirectory);
  try
    AssertTrue('an empty session loads', Reloaded.Load);
    AssertEquals('an empty session names no paths', 0, Reloaded.Count);
    AssertEquals('and has no active index', -1, Reloaded.ActiveIndex);
  finally
    Reloaded.Free;
  end;
end;

procedure TSessionTests.TwoWorkspacesKeepSeparateSessions;
var
  FailedPath: string;
  Other: TTyWorkspace;
  OtherRoot, Path: string;
  OtherSession, Session: TTySession;
begin
  Path := WriteSource('first.pas', FirstText);
  FStore.Open(Path);
  Session := TTySession.Create(FWorkspace.StateDirectory);
  try
    Session.Capture(FStore);
    Session.Save;
  finally
    Session.Free;
  end;
  OtherRoot := IncludeTrailingPathDelimiter(FRoot) + 'other';
  AssertTrue('create a second workspace root',
    ForceDirectories(OtherRoot));
  Other := TTyWorkspace.Create;
  try
    AssertTrue('the second workspace opens', Other.OpenFolder(OtherRoot));
    OtherSession := TTySession.Create(Other.StateDirectory);
    try
      AssertTrue('the second workspace has its own session',
        OtherSession.Load);
      AssertEquals('which is empty', 0, OtherSession.Count);
    finally
      OtherSession.Free;
    end;
    RemoveTestTree(Other.StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  finally
    Other.Free;
  end;
end;

procedure TSessionTests.ADroppedPathBeforeTheActiveOneStillActivatesIt;
var
  Dropped: TStringList;
  FirstPath, SecondPath, ThirdPath: string;
  Reloaded, Session: TTySession;
  Restored: TTyDocumentStore;
begin
  FirstPath := WriteSource('first.pas', FirstText);
  SecondPath := WriteSource('second.pas', SecondText);
  ThirdPath := WriteSource('third.pas', FirstText);
  FStore.Open(FirstPath);
  FStore.Open(SecondPath);
  FStore.Open(ThirdPath);
  FStore.Activate(1);
  Session := TTySession.Create(FWorkspace.StateDirectory);
  try
    Session.Capture(FStore);
    Session.Save;
  finally
    Session.Free;
  end;
  AssertTrue('remove a file before the active one',
    SysUtils.DeleteFile(FirstPath));
  Reloaded := TTySession.Create(FWorkspace.StateDirectory);
  Restored := TTyDocumentStore.Create;
  Dropped := TStringList.Create;
  try
    Reloaded.Load;
    AssertEquals('two documents reopen', 2,
      Reloaded.Restore(Restored, Dropped));
    AssertEquals('the captured active index shifted down with the drop', 0,
      Restored.ActiveIndex);
    AssertEquals('the captured active document is still the active one',
      ExpandFileName(SecondPath), Restored.Active.Path);
    AssertEquals('and the document after it is not the active one',
      ExpandFileName(ThirdPath), Restored[1].Path);
  finally
    Dropped.Free;
    Restored.Free;
    Reloaded.Free;
  end;
end;

procedure TSessionTests.TheProjectAndItsGroupsSurviveARestart;
var
  Folder: string;
  Groups: TStringList;
  Reloaded, Session: TTySession;
begin
  Folder := IncludeTrailingPathDelimiter(FRoot);
  Groups := TStringList.Create;
  Session := TTySession.Create(FWorkspace.StateDirectory);
  try
    Groups.Add(Folder + 'work.lpg');
    Groups.Add(Folder + 'tools.lpg');
    Session.CaptureProject(Folder + 'app.lpi', Groups);
    Session.Save;
  finally
    Session.Free;
    Groups.Free;
  end;
  Reloaded := TTySession.Create(FWorkspace.StateDirectory);
  try
    AssertTrue('the saved session loads', Reloaded.Load);
    AssertEquals('the active project is named', Folder + 'app.lpi',
      Reloaded.ProjectPath);
    AssertEquals('both groups are named', 2, Reloaded.GroupCount);
    AssertEquals('the first group comes first', Folder + 'work.lpg',
      Reloaded.Groups[0]);
    AssertEquals('and the second after it', Folder + 'tools.lpg',
      Reloaded.Groups[1]);
  finally
    Reloaded.Free;
  end;
end;

procedure TSessionTests.ASessionSavedBeforeProjectsWereNamedNamesNone;
var
  FirstPath: string;
  Session: TTySession;
begin
  FirstPath := WriteSource('first.pas', FirstText);
  ForceDirectories(FWorkspace.StateDirectory);
  WriteTestFile(IncludeTrailingPathDelimiter(FWorkspace.StateDirectory) +
    SessionFileName, RawByteString('schema=1'#13#10'open.0=' + FirstPath +
    #13#10'active=0'#13#10));
  Session := TTySession.Create(FWorkspace.StateDirectory);
  try
    AssertTrue('the older session loads', Session.Load);
    AssertEquals('its document is still named', 1, Session.Count);
    AssertEquals('it names no project', '', Session.ProjectPath);
    AssertEquals('and no group', 0, Session.GroupCount);
  finally
    Session.Free;
  end;
end;

initialization
  RegisterTest(TSessionTests);

end.
