unit test_diagartifact;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.diag.artifact;

type
  TDiagArtifactTests = class(TTestCase)
  published
    procedure ExportKeepsNativeWithInventoryPlusRedaction;
    procedure IncompatibleMetricsRefuseNamingMismatch;
    procedure NoisyComparisonWarnsWithoutAsserting;
  end;

implementation

procedure TDiagArtifactTests.ExportKeepsNativeWithInventoryPlusRedaction;
var
  Artifact: TTyDiagArtifact;
  Inventory, Reason: string;
begin
  Artifact := TTyDiagArtifact.Create;
  try
    Artifact.AddNativeFile('trace.raw', 'hash-a');
    Artifact.AddNativeFile('.git/index', 'hash-git');
    Artifact.SetCollector('heaptrc', '1.0', 'build-1');
    Artifact.SetRedacted(True);
    AssertTrue('redacted export succeeds',
      Artifact.TryExportBundle(False, Inventory, Reason));
    AssertTrue('export keeps the native file',
      Pos('trace.raw', Inventory) > 0);
    AssertTrue('export keeps the hash',
      Pos('hash-a', Inventory) > 0);
    AssertTrue('export marks redaction visibly',
      Pos('redacted', LowerCase(Inventory)) > 0);
    AssertTrue('source control stays out by default',
      Pos('.git/index', Inventory) = 0);
  finally
    Artifact.Free;
  end;
end;

procedure TDiagArtifactTests.IncompatibleMetricsRefuseNamingMismatch;
var
  Comparison: TTyDiagComparison;
  Delta: Double;
  Warning, Reason: string;
begin
  Comparison := TTyDiagComparison.Create;
  try
    AssertFalse('incompatible metrics refuse',
      Comparison.Compare('cpu-samples', 'leak-report', 'heaptrc',
        'heaptrc', 'artifact-1', 'artifact-1', 'full', 'full',
        100, 120, False, Delta, Warning, Reason));
    AssertTrue('the refusal names the mismatch',
      Pos('metric', LowerCase(Reason)) > 0);
  finally
    Comparison.Free;
  end;
end;

procedure TDiagArtifactTests.NoisyComparisonWarnsWithoutAsserting;
var
  Comparison: TTyDiagComparison;
  Delta: Double;
  Warning, Reason: string;
begin
  Comparison := TTyDiagComparison.Create;
  try
    AssertTrue('noisy comparison still compares',
      Comparison.Compare('cpu-samples', 'cpu-samples', 'sampler',
        'sampler', 'artifact-1', 'artifact-1', 'full', 'full',
        100, 105, True, Delta, Warning, Reason));
    AssertEquals('noisy delta stays numeric', 5, Round(Delta));
    AssertTrue('noise warns visibly',
      Pos('noise', LowerCase(Warning)) > 0);
    AssertTrue('noise never proves causality',
      Pos('prove', LowerCase(Warning)) = 0);
  finally
    Comparison.Free;
  end;
end;

initialization
  RegisterTest(TDiagArtifactTests);

end.
