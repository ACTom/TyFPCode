unit test_setaside;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, fpcunit, testregistry,
  tyfpcode.core.setaside, test_support;

type
  TSetAsideTests = class(TTestCase)
  private
    FRoot: string;
    FRunning: TProcess;
    function StartRunningCopy(const APath: string): Boolean;
    procedure StopRunningCopy;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure AnArtifactNothingHoldsStaysWhereItIs;
    procedure ARunningArtifactIsMovedAsideSoANewOneCanBeWritten;
    procedure ASecondSetAsideWhileTheFirstStillRunsTakesTheNextName;
    procedure ABuildThatLeftNothingGetsTheOldArtifactBack;
    procedure ABuildThatWroteANewArtifactKeepsIt;
    procedure CopiesNothingHoldsAreRemovedAndOthersStay;
    procedure AnOldFileWithNoArtifactBesideItIsLeftAlone;
    procedure AFileThatOnlyStartsLikeACopyIsLeftAlone;
  end;

implementation

const
  SetAsideTreeRemovalDeadlineMs = QWord(30000);

procedure TSetAsideTests.SetUp;
begin
  inherited SetUp;
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-setaside-'));
  FRunning := nil;
end;

procedure TSetAsideTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  StopRunningCopy;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + SetAsideTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the set-aside temp directory is removed: ' + FailedPath,
    Removed);
end;

function TSetAsideTests.StartRunningCopy(const APath: string): Boolean;
begin
  StopRunningCopy;
  FRunning := StartRunningCopyOfTheTests(APath);
  Result := FRunning.Running;
end;

procedure TSetAsideTests.StopRunningCopy;
begin
  test_support.StopRunningCopy(FRunning);
end;

procedure TSetAsideTests.AnArtifactNothingHoldsStaysWhereItIs;
var
  Artifact: string;
  Moved: TTySetAside;
begin
  Artifact := FRoot + 'idle.exe';
  WriteTestFile(Artifact, 'an artifact nothing runs');
  AssertFalse('nothing holds it', ArtifactInUse(Artifact));
  Moved := SetAsideArtifact(Artifact);
  AssertFalse('setting it aside does not fail', Moved.Failed);
  AssertEquals('nothing was moved', '', Moved.Path);
  AssertTrue('the artifact is still there', FileExists(Artifact));
end;

procedure TSetAsideTests.ARunningArtifactIsMovedAsideSoANewOneCanBeWritten;
var
  Artifact: string;
  Moved: TTySetAside;
begin
  Artifact := FRoot + 'running app.exe';
  AssertTrue('a copy of a program runs', StartRunningCopy(Artifact));
  AssertTrue('the running program holds its file', ArtifactInUse(Artifact));
  Moved := SetAsideArtifact(Artifact);
  AssertFalse('setting it aside does not fail: ' + Moved.Reason, Moved.Failed);
  AssertEquals('it goes beside itself with .old', Artifact + '.old',
    Moved.Path);
  AssertTrue('the running file is at its new name', FileExists(Moved.Path));
  AssertFalse('nothing is left at the old name', FileExists(Artifact));
  WriteTestFile(Artifact, 'the new build');
  AssertTrue('a new artifact can be written in its place',
    FileExists(Artifact));
  AssertTrue('and the program still runs', FRunning.Running);
end;

procedure TSetAsideTests.ASecondSetAsideWhileTheFirstStillRunsTakesTheNextName;
var
  Artifact: string;
  First, Second: TTySetAside;
  Earlier: TProcess;
begin
  Artifact := FRoot + 'app.exe';
  AssertTrue('a first copy runs', StartRunningCopy(Artifact));
  First := SetAsideArtifact(Artifact);
  AssertEquals('the first goes to .old', Artifact + '.old', First.Path);
  Earlier := FRunning;
  FRunning := nil;
  try
    AssertTrue('a second copy runs from the new file',
      StartRunningCopy(Artifact));
    Second := SetAsideArtifact(Artifact);
    AssertFalse('the second does not fail: ' + Second.Reason, Second.Failed);
    AssertEquals('it takes the next free name', Artifact + '.old2',
      Second.Path);
  finally
    Earlier.Terminate(0);
    Earlier.WaitOnExit;
    Earlier.Free;
  end;
end;

procedure TSetAsideTests.ABuildThatLeftNothingGetsTheOldArtifactBack;
var
  Artifact: string;
  Moved: TTySetAside;
begin
  Artifact := FRoot + 'app.exe';
  AssertTrue('a copy runs', StartRunningCopy(Artifact));
  Moved := SetAsideArtifact(Artifact);
  AssertTrue('the build left no artifact, so the old one comes back',
    RestoreSetAside(Artifact, Moved));
  AssertTrue('it is at its name again', FileExists(Artifact));
  AssertFalse('and no longer at the set-aside name', FileExists(Moved.Path));
end;

procedure TSetAsideTests.ABuildThatWroteANewArtifactKeepsIt;
var
  Artifact: string;
  Moved: TTySetAside;
  Kept: TStringList;
begin
  Artifact := FRoot + 'app.exe';
  AssertTrue('a copy runs', StartRunningCopy(Artifact));
  Moved := SetAsideArtifact(Artifact);
  WriteTestFile(Artifact, 'the new build');
  AssertFalse('a new artifact is not replaced by the old one',
    RestoreSetAside(Artifact, Moved));
  Kept := TStringList.Create;
  try
    Kept.LoadFromFile(Artifact);
    AssertEquals('the new build stays', 'the new build', Kept.Text.Trim);
  finally
    Kept.Free;
  end;
end;

procedure TSetAsideTests.CopiesNothingHoldsAreRemovedAndOthersStay;
var
  Artifact: string;
begin
  Artifact := FRoot + 'app.exe';
  WriteTestFile(Artifact, 'the current build');
  WriteTestFile(Artifact + '.old2', 'an earlier build nothing runs');
  AssertTrue('a copy runs from the first set-aside name',
    StartRunningCopy(Artifact + '.old'));
  AssertEquals('only the copy nothing holds is removed', 1,
    RemoveSetAsideCopies(Artifact));
  AssertFalse('the idle copy is gone', FileExists(Artifact + '.old2'));
  AssertTrue('the running copy stays', FileExists(Artifact + '.old'));
  AssertTrue('the artifact itself stays', FileExists(Artifact));
end;

procedure TSetAsideTests.AnOldFileWithNoArtifactBesideItIsLeftAlone;
var
  Artifact: string;
begin
  Artifact := FRoot + 'notes.txt';
  WriteTestFile(Artifact + '.old', 'somebody''s own old notes');
  AssertEquals('nothing is removed', 0, RemoveSetAsideCopies(Artifact));
  AssertTrue('a .old file whose artifact is absent is not ours to delete',
    FileExists(Artifact + '.old'));
end;

procedure TSetAsideTests.AFileThatOnlyStartsLikeACopyIsLeftAlone;
var
  Artifact: string;
begin
  Artifact := FRoot + 'app.exe';
  WriteTestFile(Artifact, 'the current build');
  WriteTestFile(Artifact + '.older', 'not a copy');
  WriteTestFile(Artifact + '.old.txt', 'not a copy either');
  AssertEquals('nothing is removed', 0, RemoveSetAsideCopies(Artifact));
  AssertTrue('a name that goes on past .old stays',
    FileExists(Artifact + '.older'));
  AssertTrue('and so does one with its own extension',
    FileExists(Artifact + '.old.txt'));
end;

initialization
  RegisterTest(TSetAsideTests);

end.
