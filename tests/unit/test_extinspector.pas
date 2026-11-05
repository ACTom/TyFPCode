unit test_extinspector;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.inspector;

type
  TExtInspectorTests = class(TTestCase)
  published
    procedure TraceRecordsHelloPlusLease;
    procedure SessionFilterNarrows;
    procedure SecretsRedactVisibly;
  end;

implementation

procedure TExtInspectorTests.TraceRecordsHelloPlusLease;
var
  Inspector: TTyExtInspector;
begin
  Inspector := TTyExtInspector.Create;
  try
    Inspector.RecordLine('out', 'session-1', 'HELLO demo-ext host-1 1.0',
      1, 100);
    Inspector.RecordLine('in', 'session-1', 'LEASE demo-ext host-1',
      1, 120);
    AssertEquals('trace records two rows', 2, Inspector.RowCount);
    AssertTrue('first row names hello',
      Pos('HELLO', Inspector.RowDisplay(0)) > 0);
    AssertTrue('second row names the lease',
      Pos('LEASE', Inspector.RowDisplay(1)) > 0);
    AssertTrue('timing names the rows',
      Pos('2', Inspector.TimingSummary) > 0);
  finally
    Inspector.Free;
  end;
end;

procedure TExtInspectorTests.SessionFilterNarrows;
var
  Inspector: TTyExtInspector;
begin
  Inspector := TTyExtInspector.Create;
  try
    Inspector.RecordLine('out', 'session-1', 'HELLO demo-ext host-1 1.0',
      1, 100);
    Inspector.RecordLine('out', 'session-2', 'HELLO demo-ext host-2 1.0',
      1, 110);
    AssertEquals('session filter narrows to one row', 1,
      Inspector.FilteredCount('session-1'));
    AssertTrue('filtered text names the session',
      Pos('session-1', Inspector.FilteredText('session-1')) > 0);
    AssertTrue('filtered text hides the other session',
      Pos('session-2', Inspector.FilteredText('session-1')) = 0);
  finally
    Inspector.Free;
  end;
end;

procedure TExtInspectorTests.SecretsRedactVisibly;
var
  Inspector: TTyExtInspector;
  Shown: string;
begin
  Inspector := TTyExtInspector.Create;
  try
    Inspector.RecordLine('out', 'session-1',
      'COMMAND demo-ext.run token=abc123-secret', 1, 100);
    Shown := Inspector.RowDisplay(0);
    AssertTrue('the secret never shows',
      Pos('abc123-secret', Shown) = 0);
    AssertTrue('redaction is visible',
      (Pos('***', Shown) > 0) or
      (Pos('redacted', LowerCase(Shown)) > 0));
  finally
    Inspector.Free;
  end;
end;

initialization
  RegisterTest(TExtInspectorTests);

end.
