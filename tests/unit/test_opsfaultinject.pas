unit test_opsfaultinject;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.faultinject;

type
  TOpsFaultInjectTests = class(TTestCase)
  published
    procedure InjectedCrashKeepsRecovery;
    procedure InjectedTimeoutKeepsRecoveryWithReport;
    procedure UnknownTargetRefuses;
  end;

implementation

procedure TOpsFaultInjectTests.InjectedCrashKeepsRecovery;
var
  Injector: TTyOpsFaultInject;
  RecoveryKept: Boolean;
  Verdict: string;
begin
  Injector := TTyOpsFaultInject.Create;
  try
    AssertTrue('injected crash coordinates',
      Injector.Inject('host', 'crash', False, True, RecoveryKept, Verdict));
    AssertTrue('recovery survives the crash', RecoveryKept);
    AssertTrue('the verdict names recovery',
      Pos('recovery', LowerCase(Verdict)) > 0);
  finally
    Injector.Free;
  end;
end;

procedure TOpsFaultInjectTests.InjectedTimeoutKeepsRecoveryWithReport;
var
  Injector: TTyOpsFaultInject;
  RecoveryKept: Boolean;
  Verdict: string;
begin
  Injector := TTyOpsFaultInject.Create;
  try
    AssertTrue('injected timeout coordinates',
      Injector.Inject('worker', 'timeout', True, True, RecoveryKept, Verdict));
    AssertTrue('recovery survives the timeout', RecoveryKept);
    AssertTrue('the verdict names recovery',
      Pos('recovery', LowerCase(Verdict)) > 0);
  finally
    Injector.Free;
  end;
end;

procedure TOpsFaultInjectTests.UnknownTargetRefuses;
var
  Injector: TTyOpsFaultInject;
  RecoveryKept: Boolean;
  Verdict: string;
begin
  Injector := TTyOpsFaultInject.Create;
  try
    AssertFalse('unknown targets refuse',
      Injector.Inject('frobnicate', 'crash', False, False, RecoveryKept, Verdict));
    AssertTrue('the refusal names the target',
      Pos('frobnicate', LowerCase(Verdict)) > 0);
  finally
    Injector.Free;
  end;
end;

initialization
  RegisterTest(TOpsFaultInjectTests);

end.
