unit test_testcoverage;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.test.coverage;

type
  TTestCoverageTests = class(TTestCase)
  published
    procedure CoverageBindsToItsRun;
    procedure CrossContextMergeRefuses;
    procedure SameContextMergeCopies;
  end;

implementation

procedure TTestCoverageTests.CoverageBindsToItsRun;
var
  Hits: Integer;
  Store: TTyCoverageStore;
begin
  Store := TTyCoverageStore.Create;
  try
    Store.NoteLine('run-a', 'artifact-1', 'ctx-a', 'snap-1', 'main.pas',
      42, 3);
    AssertTrue('the stored line reads back',
      Store.TryLineHits('run-a', 'artifact-1', 'snap-1', 'main.pas', 42,
        Hits));
    AssertEquals('the stored hits survive', 3, Hits);
    AssertFalse('another run never sees foreign hits',
      Store.TryLineHits('run-b', 'artifact-1', 'snap-1', 'main.pas', 42,
        Hits));
  finally
    Store.Free;
  end;
end;

procedure TTestCoverageTests.CrossContextMergeRefuses;
var
  Reason: string;
  Store: TTyCoverageStore;
begin
  Store := TTyCoverageStore.Create;
  try
    Store.NoteLine('run-a', 'artifact-1', 'ctx-a', 'snap-1', 'main.pas',
      42, 3);
    Store.NoteLine('run-b', 'artifact-1', 'ctx-b', 'snap-1', 'main.pas',
      42, 1);
    AssertFalse('cross-context merge refuses',
      Store.TryMerge('run-a', 'run-b', Reason));
    AssertTrue('the refusal names the context',
      Pos('context', Reason) > 0);
  finally
    Store.Free;
  end;
end;

procedure TTestCoverageTests.SameContextMergeCopies;
var
  Hits: Integer;
  Reason: string;
  Store: TTyCoverageStore;
begin
  Store := TTyCoverageStore.Create;
  try
    Store.NoteLine('run-a', 'artifact-1', 'ctx-a', 'snap-1', 'main.pas',
      42, 3);
    Store.NoteLine('run-b', 'artifact-1', 'ctx-a', 'snap-1', 'main.pas',
      10, 1);
    AssertTrue('same-context merge allows',
      Store.TryMerge('run-a', 'run-b', Reason));
    AssertTrue('the merged line reaches the target',
      Store.TryLineHits('run-b', 'artifact-1', 'snap-1', 'main.pas', 42,
        Hits));
    AssertEquals('the merged hits survive', 3, Hits);
  finally
    Store.Free;
  end;
end;

initialization
  RegisterTest(TTestCoverageTests);

end.
