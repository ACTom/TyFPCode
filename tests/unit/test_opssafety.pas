unit test_opssafety;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.safety;

type
  TOpsSafetyTests = class(TTestCase)
  published
    procedure SafeModesNameOmittedCapabilities;
    procedure ShutdownWithTimeoutKeepsRecoveryData;
    procedure BundlesRedactSecretsVisibly;
  end;

implementation

procedure TOpsSafetyTests.SafeModesNameOmittedCapabilities;
var
  Safety: TTyOpsSafety;
begin
  Safety := TTyOpsSafety.Create;
  try
    AssertTrue('core safe names extensions',
      Pos('extension', LowerCase(Safety.ModeBanner('core-safe'))) > 0);
    AssertTrue('extension safe names extensions',
      Pos('extension', LowerCase(Safety.ModeBanner('extension-safe'))) > 0);
    AssertTrue('designer safe names profile',
      Pos('profile', LowerCase(Safety.ModeBanner('designer-safe'))) > 0);
    AssertTrue('recovery names omitted runtime',
      Pos('runtime', LowerCase(Safety.ModeBanner('recovery-session'))) > 0);
  finally
    Safety.Free;
  end;
end;

procedure TOpsSafetyTests.ShutdownWithTimeoutKeepsRecoveryData;
var
  Safety: TTyOpsSafety;
  RecoveryKept: Boolean;
  Reason: string;
begin
  Safety := TTyOpsSafety.Create;
  try
    AssertTrue('shutdown keeps recovery on timeout',
      Safety.TryShutdown(True, True, RecoveryKept, Reason));
    AssertTrue('recovery data survives the timeout', RecoveryKept);
    AssertTrue('the verdict names recovery',
      Pos('recovery', LowerCase(Reason)) > 0);
  finally
    Safety.Free;
  end;
end;

procedure TOpsSafetyTests.BundlesRedactSecretsVisibly;
var
  Safety: TTyOpsSafety;
  Bundle: string;
begin
  Safety := TTyOpsSafety.Create;
  try
    Bundle := Safety.RedactedBundle('token=abc123-secret path=C:' + PathDelim + 'work');
    AssertTrue('the secret never shows',
      Pos('abc123-secret', Bundle) = 0);
    AssertTrue('redaction is visible',
      (Pos('***', Bundle) > 0) or (Pos('redacted', LowerCase(Bundle)) > 0));
    AssertTrue('the bundle keeps its manifest',
      Pos('manifest', LowerCase(Bundle)) > 0);
  finally
    Safety.Free;
  end;
end;

initialization
  RegisterTest(TOpsSafetyTests);

end.
