unit test_extdevprofile;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, test_support,
  tyfpcode.ext.devprofile;

type
  TExtDevProfileTests = class(TTestCase)
  private
    FRoot: string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure RootsStayUnderTheDevRoot;
    procedure EscapeRefusesByName;
    procedure NormalProfileStaysUntouched;
  end;

implementation

procedure TExtDevProfileTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-devprofile-');
end;

procedure TExtDevProfileTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the devprofile temp directory is removed: ' +
    FailedPath, Removed);
end;

procedure TExtDevProfileTests.RootsStayUnderTheDevRoot;
var
  Profile: TTyExtDevProfile;
  DevRoot: string;
begin
  DevRoot := IncludeTrailingPathDelimiter(FRoot) + 'dev';
  Profile := TTyExtDevProfile.Create;
  try
    Profile.SetRoot(DevRoot);
    AssertTrue('extensions stay under the dev root',
      Pos(ExpandFileName(DevRoot),
        ExpandFileName(Profile.ExtensionsRoot)) = 1);
    AssertTrue('state stays under the dev root',
      Pos(ExpandFileName(DevRoot),
        ExpandFileName(Profile.StateRoot)) = 1);
    AssertTrue('logs stay under the dev root',
      Pos(ExpandFileName(DevRoot),
        ExpandFileName(Profile.LogsRoot)) = 1);
    AssertTrue('traces stay under the dev root',
      Pos(ExpandFileName(DevRoot),
        ExpandFileName(Profile.TracesRoot)) = 1);
  finally
    Profile.Free;
  end;
end;

procedure TExtDevProfileTests.EscapeRefusesByName;
var
  Full, Reason: string;
  Profile: TTyExtDevProfile;
begin
  Profile := TTyExtDevProfile.Create;
  try
    Profile.SetRoot(IncludeTrailingPathDelimiter(FRoot) + 'dev');
    AssertFalse('dotdot escape refuses',
      Profile.TryJoin(Profile.ExtensionsRoot,
        '..' + PathDelim + 'escape', Full, Reason));
    AssertTrue('the refusal names the escape',
      (Pos('..', Reason) > 0) or (Pos('escape', LowerCase(Reason)) > 0));
  finally
    Profile.Free;
  end;
end;

procedure TExtDevProfileTests.NormalProfileStaysUntouched;
var
  DevRoot, NormalRoot: string;
  Profile: TTyExtDevProfile;
begin
  DevRoot := IncludeTrailingPathDelimiter(FRoot) + 'dev';
  NormalRoot := IncludeTrailingPathDelimiter(FRoot) + 'normal';
  AssertTrue('create the normal root',
    ForceDirectories(NormalRoot));
  Profile := TTyExtDevProfile.Create;
  try
    Profile.SetRoot(DevRoot);
    Profile.SetNormalRoot(NormalRoot);
    AssertFalse('the dev extensions root is not under normal',
      Profile.IsUnderNormal(Profile.ExtensionsRoot));
    AssertFalse('the normal root is not under dev',
      Profile.IsUnderDev(NormalRoot));
    AssertFalse('no trace file lands under normal',
      FileExists(IncludeTrailingPathDelimiter(NormalRoot) +
        'trace.log'));
  finally
    Profile.Free;
  end;
end;

initialization
  RegisterTest(TExtDevProfileTests);

end.
