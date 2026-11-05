unit test_testdebuglink;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.core.launchprofile,
  tyfpcode.test.debuglink;

type
  TTestDebugLinkTests = class(TTestCase)
  published
    procedure LinkKeepsTestWhileStopped;
    procedure LargerScopeStatesActualScope;
    procedure DebugIntentCarriesTestPlusArtifactPlusScope;
    procedure DebugProfileCarriesArtifactAndSelection;
    procedure UnlinkClearsLink;
  end;

implementation

procedure TTestDebugLinkTests.LinkKeepsTestWhileStopped;
var
  Link: TTyTestDebugLink;
begin
  Link := TTyTestDebugLink.Create;
  try
    Link.LinkTest('TMathTests.Adds', 'dbg-1');
    Link.NoteDebugStopped('dbg-1');
    AssertTrue('the link survives the stop', Link.IsLinked);
    AssertEquals('the running test is retained', 'TMathTests.Adds',
      Link.LinkedTest);
  finally
    Link.Free;
  end;
end;

procedure TTestDebugLinkTests.LargerScopeStatesActualScope;
var
  Actual, Reason: string;
  Link: TTyTestDebugLink;
begin
  Link := TTyTestDebugLink.Create;
  try
    AssertTrue('the suite selection resolves',
      Link.TryResolveScope('TMathTests.Adds', 'TMathTests', Actual, Reason));
    AssertEquals('the actual scope names the suite', 'TMathTests', Actual);
    AssertTrue('the scope states its honesty',
      (Pos('suite', Reason) > 0) or (Pos('scope', Reason) > 0));
  finally
    Link.Free;
  end;
end;

procedure TTestDebugLinkTests.UnlinkClearsLink;
var
  Link: TTyTestDebugLink;
begin
  Link := TTyTestDebugLink.Create;
  try
    Link.LinkTest('TMathTests.Adds', 'dbg-1');
    Link.Unlink;
    AssertFalse('unlink clears the link', Link.IsLinked);
  finally
    Link.Free;
  end;
end;

procedure TTestDebugLinkTests.DebugIntentCarriesTestPlusArtifactPlusScope;
var
  Intent: TTyTestDebugIntent;
  Link: TTyTestDebugLink;
  Reason: string;
begin
  Link := TTyTestDebugLink.Create;
  try
    AssertTrue('the selection builds its debug intent',
      Link.TryBuildIntent('TMathTests.Adds', 'artifact-7', 'TMathTests',
        Intent, Reason));
    AssertEquals('the intent keeps the test', 'TMathTests.Adds',
      Intent.TestName);
    AssertEquals('the intent keeps the artifact', 'artifact-7',
      Intent.ArtifactId);
    AssertEquals('the intent keeps the honest scope', 'TMathTests',
      Intent.DebugScope);
  finally
    Link.Free;
  end;
end;

procedure TTestDebugLinkTests.DebugProfileCarriesArtifactAndSelection;
var
  Link: TTyTestDebugLink;
  Profile: TTyLaunchProfile;
  Reason: string;
begin
  Link := TTyTestDebugLink.Create;
  try
    AssertTrue('the selection builds its launch profile',
      Link.TryBuildProfile('TMathTests.Adds', 'artifact-7', 'TMathTests',
        'tests.exe', Profile, Reason));
    AssertEquals('the profile keeps the artifact', 'artifact-7',
      Profile.ArtifactId);
    AssertEquals('the profile keeps the executable', 'tests.exe',
      Profile.Executable);
    AssertEquals('the profile keeps the selection', 'TMathTests.Adds',
      Profile.Arguments[0]);
  finally
    Link.Free;
  end;
end;

initialization
  RegisterTest(TTestDebugLinkTests);

end.
