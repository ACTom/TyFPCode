unit test_debugsourcemap;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.sourcemap;

type
  TDebugSourceMapTests = class(TTestCase)
  published
    procedure IdenticalHashMapsExactly;
    procedure ChangedSourceMarksVisibly;
    procedure UnreliableSourceOpensTheSnapshot;
    procedure BreakpointAfterChangeStaysPending;
  end;

implementation

procedure TDebugSourceMapTests.IdenticalHashMapsExactly;
var
  Mapped: TTyDebugMappedLocation;
  Mapper: TTyDebugSourceMapper;
begin
  Mapper := TTyDebugSourceMapper.Create;
  try
    Mapper.RegisterArtifactSource('artifact-1', 'D:\work\demo\main.pas',
      'hash-stable');
    AssertTrue('the identical source maps',
      Mapper.Map('artifact-1', 'D:\work\demo\main.pas', 'hash-stable',
        42, Mapped));
    AssertTrue('the identical source maps exactly',
      Mapped.State = dsmExact);
    AssertEquals('the exact line survives', 42, Mapped.DisplayLine);
    AssertTrue('the exact mapping stays current',
      Pos('current', Mapped.Message) > 0);
  finally
    Mapper.Free;
  end;
end;

procedure TDebugSourceMapTests.ChangedSourceMarksVisibly;
var
  Mapped: TTyDebugMappedLocation;
  Mapper: TTyDebugSourceMapper;
begin
  Mapper := TTyDebugSourceMapper.Create;
  try
    Mapper.RegisterArtifactSource('artifact-1', 'D:\work\demo\main.pas',
      'hash-built');
    AssertTrue('the changed source still answers',
      Mapper.Map('artifact-1', 'D:\work\demo\main.pas', 'hash-edited',
        42, Mapped));
    AssertTrue('the changed source never paints as current',
      Mapped.State <> dsmExact);
    AssertTrue('the changed source marks visibly',
      Mapped.State = dsmChanged);
    AssertTrue('the mark names the change',
      Pos('changed', Mapped.Message) > 0);
  finally
    Mapper.Free;
  end;
end;

procedure TDebugSourceMapTests.UnreliableSourceOpensTheSnapshot;
var
  Mapped: TTyDebugMappedLocation;
  Mapper: TTyDebugSourceMapper;
begin
  Mapper := TTyDebugSourceMapper.Create;
  try
    AssertTrue('the unknown source still answers',
      Mapper.Map('artifact-9', 'D:\work\demo\missing.pas', 'hash-any',
        10, Mapped));
    AssertTrue('the unreliable source opens the snapshot',
      Mapped.State = dsmSnapshot);
    AssertTrue('the snapshot path survives',
      Mapped.SnapshotPath <> '');
    AssertTrue('the snapshot names itself',
      Pos('snapshot', Mapped.Message) > 0);
  finally
    Mapper.Free;
  end;
end;

procedure TDebugSourceMapTests.BreakpointAfterChangeStaysPending;
var
  Mapper: TTyDebugSourceMapper;
begin
  Mapper := TTyDebugSourceMapper.Create;
  try
    Mapper.RegisterArtifactSource('artifact-1', 'D:\work\demo\main.pas',
      'hash-built');
    AssertFalse('a breakpoint on identical source never pends',
      Mapper.BreakpointStaysPending('artifact-1',
        'D:\work\demo\main.pas', 'hash-built'));
    AssertTrue('a breakpoint after a change stays pending',
      Mapper.BreakpointStaysPending('artifact-1',
        'D:\work\demo\main.pas', 'hash-edited'));
    AssertTrue('restart after a change proposes a rebuild',
      Mapper.RestartProposesRebuild('artifact-1',
        'D:\work\demo\main.pas', 'hash-edited', False));
    AssertFalse('restart on identical source proposes nothing',
      Mapper.RestartProposesRebuild('artifact-1',
        'D:\work\demo\main.pas', 'hash-built', False));
  finally
    Mapper.Free;
  end;
end;

initialization
  RegisterTest(TDebugSourceMapTests);

end.
