unit test_opsbroker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ops.broker;

type
  TOpsBrokerTests = class(TTestCase)
  published
    procedure RoutingGrantsOneOwnerPerWorkspace;
    procedure StaleRegistrationExpiresByName;
    procedure BrokerFailureStillStartsIsolated;
  end;

implementation

procedure TOpsBrokerTests.RoutingGrantsOneOwnerPerWorkspace;
var
  Broker: TTyOpsBroker;
  Lease, Reason: string;
begin
  Broker := TTyOpsBroker.Create;
  try
    AssertTrue('the first owner acquires',
      Broker.TryAcquire('ws-1', 'owner-1', 'req-1', 1, 1000, Lease, Reason));
    AssertEquals('the first owner routes', 'owner-1',
      Broker.OwnerOf('ws-1'));
    AssertFalse('a second owner never takes the same workspace',
      Broker.TryAcquire('ws-1', 'owner-2', 'req-2', 1, 1100, Lease, Reason));
    AssertEquals('routing stays on the first owner', 'owner-1',
      Broker.OwnerOf('ws-1'));
  finally
    Broker.Free;
  end;
end;

procedure TOpsBrokerTests.StaleRegistrationExpiresByName;
var
  Broker: TTyOpsBroker;
  Lease, Reason: string;
begin
  Broker := TTyOpsBroker.Create;
  try
    AssertTrue('the first owner acquires',
      Broker.TryAcquire('ws-1', 'owner-1', 'req-1', 1, 1000, Lease, Reason));
    AssertFalse('an expired lease expires by name',
      Broker.TryHeartbeat('ws-1', 'owner-1', 5000, Reason));
    AssertTrue('the refusal names stale',
      Pos('stale', LowerCase(Reason)) > 0);
    AssertTrue('a fresh owner takes the expired workspace',
      Broker.TryAcquire('ws-1', 'owner-2', 'req-2', 1, 5100, Lease, Reason));
    AssertEquals('routing moves to the fresh owner', 'owner-2',
      Broker.OwnerOf('ws-1'));
  finally
    Broker.Free;
  end;
end;

procedure TOpsBrokerTests.BrokerFailureStillStartsIsolated;
var
  Broker: TTyOpsBroker;
  Reason: string;
begin
  Broker := TTyOpsBroker.Create;
  try
    Broker.SetAvailable(False);
    AssertTrue('isolated start never needs the broker',
      Broker.TryStartIsolated('ws-1', Reason));
    AssertTrue('isolated start names itself',
      Pos('isolated', LowerCase(Reason)) > 0);
  finally
    Broker.Free;
  end;
end;

initialization
  RegisterTest(TOpsBrokerTests);

end.
