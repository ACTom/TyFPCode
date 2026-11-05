unit test_extbindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.bindings;

type
  TExtBindingsTests = class(TTestCase)
  published
    procedure GeneratedTextNamesUnitPlusHelloPlusLeasePlusCommand;
    procedure DeterministicRerunIsByteIdentical;
  end;

implementation

procedure TExtBindingsTests.GeneratedTextNamesUnitPlusHelloPlusLeasePlusCommand;
var
  Bindings: TTyExtBindings;
  Text: string;
begin
  Bindings := TTyExtBindings.Create;
  try
    Bindings.SetIdentity('demo-ext');
    Bindings.AddCommand('demo-ext.say-hello');
    Bindings.AddProvider('demo-view');
    Text := Bindings.Generate;
    AssertTrue('generated text names the unit',
      Pos('demo_ext_bindings', Text) > 0);
    AssertTrue('generated text names the protocol',
      Pos('tyfpcode-ext', Text) > 0);
    AssertTrue('generated text names hello',
      Pos('HELLO', Text) > 0);
    AssertTrue('generated text names the lease',
      Pos('LEASE', Text) > 0);
    AssertTrue('generated text names the command',
      Pos('say-hello', Text) > 0);
  finally
    Bindings.Free;
  end;
end;

procedure TExtBindingsTests.DeterministicRerunIsByteIdentical;
var
  First: TTyExtBindings;
  Second: TTyExtBindings;
  FirstText, SecondText: string;
begin
  First := TTyExtBindings.Create;
  Second := TTyExtBindings.Create;
  try
    First.SetIdentity('demo-ext');
    First.AddCommand('demo-ext.zulu');
    First.AddCommand('demo-ext.alpha');
    First.AddProvider('zulu-view');
    First.AddProvider('alpha-view');
    Second.SetIdentity('demo-ext');
    Second.AddCommand('demo-ext.alpha');
    Second.AddCommand('demo-ext.zulu');
    Second.AddProvider('alpha-view');
    Second.AddProvider('zulu-view');
    FirstText := First.Generate;
    SecondText := Second.Generate;
    AssertEquals('deterministic rerun is byte-identical',
      FirstText, SecondText);
    AssertEquals('rerun on the same instance is stable',
      FirstText, First.Generate);
  finally
    First.Free;
    Second.Free;
  end;
end;

initialization
  RegisterTest(TExtBindingsTests);

end.
