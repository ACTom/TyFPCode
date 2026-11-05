unit test_extmockbroker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.mockbroker;

type
  TExtMockBrokerTests = class(TTestCase)
  published
    procedure MockAnswersDeterministically;
  end;

implementation

procedure TExtMockBrokerTests.MockAnswersDeterministically;
var
  Broker: TTyExtMockBroker;
begin
  Broker := TTyExtMockBroker.Create;
  try
    AssertEquals('hello is acknowledged',
      'HELLO-ACK demo-ext host-1 1.0',
      Broker.Answer('HELLO demo-ext host-1 1.0'));
    AssertEquals('negotiation grants a lease',
      'LEASE demo-ext host-1',
      Broker.Answer('NEGOTIATE demo-ext host-1 1.0'));
    AssertEquals('activation activates',
      'ACTIVATED demo-ext',
      Broker.Answer('ACTIVATE demo-ext session-1 1'));
    AssertEquals('commands answer with ok',
      'RESULT demo-ext.say-hello=ok',
      Broker.Answer('COMMAND demo-ext.say-hello session-1 1'));
    AssertEquals('views render text',
      'VIEW text demo-view generation=1',
      Broker.Answer('VIEW demo-view session-1 1'));
    AssertEquals('providers answer by name',
      'PROVIDER-ANSWER demo-view',
      Broker.Answer('PROVIDER demo-view session-1 1'));
    AssertEquals('unknown lines error by name',
      'ERROR unknown extension command and was refused.',
      Broker.Answer('GIBBERISH'));
    AssertEquals('rerun is identical',
      Broker.Answer('ACTIVATE demo-ext session-1 1'),
      Broker.Answer('ACTIVATE demo-ext session-1 1'));
  finally
    Broker.Free;
  end;
end;

initialization
  RegisterTest(TExtMockBrokerTests);

end.
