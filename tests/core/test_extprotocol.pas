unit test_extprotocol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.ext.protocol;

type
  TExtProtocolTests = class(TTestCase)
  published
    procedure MatchingMajorsNegotiateWithLease;
    procedure MismatchedMajorsRefuseNamingMajor;
    procedure StaleSessionAnswersDiscard;
  end;

implementation

procedure TExtProtocolTests.MatchingMajorsNegotiateWithLease;
var
  Lease, Reason: string;
begin
  AssertTrue('matching majors negotiate',
    TTyExtensionProtocol.Negotiate('demo-ext', 'host-1', 1, 1, 0, 0,
      Lease, Reason));
  AssertTrue('a lease is granted', Lease <> '');
  AssertTrue('the lease names the extension',
    Pos('demo-ext', Lease) > 0);
end;

procedure TExtProtocolTests.MismatchedMajorsRefuseNamingMajor;
var
  Lease, Reason: string;
begin
  AssertFalse('mismatched majors refuse',
    TTyExtensionProtocol.Negotiate('demo-ext', 'host-1', 2, 1, 0, 0,
      Lease, Reason));
  AssertTrue('the refusal names the major',
    Pos('2', Reason) > 0);
end;

procedure TExtProtocolTests.StaleSessionAnswersDiscard;
var
  Reason: string;
begin
  AssertFalse('stale session answers discard',
    TTyExtensionProtocol.TryAcceptAnswer('host-2', 'host-1', 5, 5,
      Reason));
  AssertTrue('the discard names the session',
    Pos('host-1', Reason) > 0);
end;

initialization
  RegisterTest(TExtProtocolTests);

end.
