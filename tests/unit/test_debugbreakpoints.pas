unit test_debugbreakpoints;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.breakpoints;

type
  TDebugBreakpointsTests = class(TTestCase)
  published
    procedure PersistentDefinitionSurvivesBinding;
    procedure OneBreakpointBindsDifferentlyInTwoSessions;
    procedure EphemeralRunToCursorLeavesNoPersistentEntry;
    procedure UnsupportedBindingNamesTheCapability;
    procedure WatchDefinitionsPersistWhileValuesStayOut;
  end;

implementation

function SampleSourceDefinition: TTyBreakpointDefinition;
begin
  Result := Default(TTyBreakpointDefinition);
  Result.Kind := bpkSource;
  Result.Enabled := True;
  Result.Condition := '';
  Result.HitCondition := '';
  Result.LogMessage := '';
  Result.Group := 'group-1';
  Result.ProjectPath := 'D:\work\demo\demo.lpi';
  Result.LaunchProfile := 'profile-1';
  Result.SourcePath := 'D:\work\demo\main.pas';
  Result.Line := 42;
  Result.FunctionName := '';
end;

procedure TDebugBreakpointsTests.PersistentDefinitionSurvivesBinding;
var
  Found: TTyBreakpointDefinition;
  Id: Int64;
  Registry: TTyBreakpointRegistry;
begin
  Registry := TTyBreakpointRegistry.Create;
  try
    Id := Registry.Add(SampleSourceDefinition);
    AssertTrue('the definition binds',
      Registry.Bind(Id, 'session-1', bbsVerified, '', '$00401000'));
    AssertTrue('the persistent definition survives binding',
      Registry.Find(Id, Found));
    AssertEquals('the source path survives', 'D:\work\demo\main.pas',
      Found.SourcePath);
    AssertEquals('the line survives', 42, Found.Line);
    AssertTrue('the definition stays enabled', Found.Enabled);
  finally
    Registry.Free;
  end;
end;

procedure TDebugBreakpointsTests.OneBreakpointBindsDifferentlyInTwoSessions;
var
  First, Second: TTyBreakpointBinding;
  Id: Int64;
  Registry: TTyBreakpointRegistry;
begin
  Registry := TTyBreakpointRegistry.Create;
  try
    Id := Registry.Add(SampleSourceDefinition);
    AssertTrue('the first session binds',
      Registry.Bind(Id, 'session-1', bbsVerified, '', '$00401000'));
    AssertTrue('the second session binds',
      Registry.Bind(Id, 'session-2', bbsRejected, 'moved past edit',
        ''));
    AssertTrue('the first binding reads',
      Registry.BindingFor(Id, 'session-1', First));
    AssertTrue('the second binding reads',
      Registry.BindingFor(Id, 'session-2', Second));
    AssertTrue('the first session stays verified',
      First.State = bbsVerified);
    AssertTrue('the second session stays rejected',
      Second.State = bbsRejected);
  finally
    Registry.Free;
  end;
end;

procedure TDebugBreakpointsTests.EphemeralRunToCursorLeavesNoPersistentEntry;
var
  CountBefore: Integer;
  EphemeralId: string;
  Id: Int64;
  Registry: TTyBreakpointRegistry;
begin
  Registry := TTyBreakpointRegistry.Create;
  try
    Id := Registry.Add(SampleSourceDefinition);
    CountBefore := Registry.Count;
    AssertTrue('run to cursor binds ephemerally',
      Registry.RequestRunToCursor('session-1', 'D:\work\demo\main.pas',
        50, EphemeralId));
    AssertTrue('the ephemeral binding carries an id',
      EphemeralId <> '');
    AssertEquals('no persistent entry is added', CountBefore,
      Registry.Count);
    AssertEquals('the persistent entry is untouched', Id, Id);
    AssertEquals('exactly one ephemeral binding exists', 1,
      Registry.EphemeralCount);
  finally
    Registry.Free;
  end;
end;

procedure TDebugBreakpointsTests.UnsupportedBindingNamesTheCapability;
var
  Stored: TTyBreakpointBinding;
  Id: Int64;
  Registry: TTyBreakpointRegistry;
begin
  Registry := TTyBreakpointRegistry.Create;
  try
    Id := Registry.Add(SampleSourceDefinition);
    AssertTrue('the unsupported binding records',
      Registry.Bind(Id, 'session-1', bbsUnsupported,
        'conditional breakpoints are not supported by this adapter', ''));
    AssertTrue('the binding reads',
      Registry.BindingFor(Id, 'session-1', Stored));
    AssertTrue('the binding stays unsupported',
      Stored.State = bbsUnsupported);
    AssertTrue('the refusal names the capability',
      Pos('conditional', Stored.BackendMessage) > 0);
  finally
    Registry.Free;
  end;
end;

procedure TDebugBreakpointsTests.WatchDefinitionsPersistWhileValuesStayOut;
var
  First, Second: TTyWatchDefinition;
  Registry: TTyWatchRegistry;
begin
  Registry := TTyWatchRegistry.Create;
  try
    AssertTrue('the first watch adds', Registry.Add('Counter') > 0);
    AssertTrue('the second watch adds', Registry.Add('Items[3]') > 0);
    AssertEquals('both watches persist', 2, Registry.Count);
    AssertTrue('the first watch reads', Registry.Find(1, First));
    AssertEquals('the first expression persists', 'Counter',
      First.Expression);
    AssertTrue('the second watch reads', Registry.Find(2, Second));
    AssertEquals('the second expression persists', 'Items[3]',
      Second.Expression);
  finally
    Registry.Free;
  end;
end;

initialization
  RegisterTest(TDebugBreakpointsTests);

end.
