unit test_debugprotocol;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.protocol;

type
  TDebugProtocolTests = class(TTestCase)
  published
    procedure RequestRoundTripsWithEpochIdentity;
    procedure StaleEpochRefusesByName;
    procedure UnknownVerbRefusesNamingTheVerb;
    procedure LargePayloadRequiresFileReference;
    procedure TheSteppingAndBreakpointVerbsRoundTripByName;
    procedure AnEventResponseRoundTrips;
  end;

implementation

procedure TDebugProtocolTests.RequestRoundTripsWithEpochIdentity;
var
  Decoded: TTyDebugRequest;
  Reason: string;
  Request: TTyDebugRequest;
begin
  Request := Default(TTyDebugRequest);
  Request.Verb := dbgBreak;
  Request.Correlation := 4242;
  Request.SessionId := 'session-1';
  Request.StopEpoch := 3;
  Request.ProcessId := 11;
  Request.ThreadId := 13;
  Request.FrameId := 17;
  Request.Payload := 'main.lpr(42,5)';
  Request.PayloadIsFile := False;
  AssertTrue('a request encodes and decodes',
    TTyDebugProtocol.DecodeRequest(
      TTyDebugProtocol.EncodeRequest(Request), Decoded, Reason));
  AssertTrue('the verb survives', Decoded.Verb = dbgBreak);
  AssertEquals('the correlation survives', Int64(4242),
    Decoded.Correlation);
  AssertEquals('the session survives', 'session-1', Decoded.SessionId);
  AssertEquals('the epoch survives', Int64(3), Decoded.StopEpoch);
  AssertEquals('the process survives', Int64(11), Decoded.ProcessId);
  AssertEquals('the thread survives', Int64(13), Decoded.ThreadId);
  AssertEquals('the frame survives', Int64(17), Decoded.FrameId);
end;

procedure TDebugProtocolTests.StaleEpochRefusesByName;
var
  Reason: string;
  Request: TTyDebugRequest;
begin
  Request := Default(TTyDebugRequest);
  Request.Verb := dbgVariables;
  Request.SessionId := 'session-1';
  Request.StopEpoch := 2;
  Request.ProcessId := 11;
  Request.ThreadId := 13;
  Request.FrameId := 17;
  AssertTrue('an older epoch is stale',
    TTyDebugProtocol.IsStaleResult(Request, 'session-1', 3, Reason));
  AssertTrue('the refusal names StopEpoch', Pos('StopEpoch', Reason) > 0);
  Request.StopEpoch := 3;
  AssertFalse('the current epoch is never stale',
    TTyDebugProtocol.IsStaleResult(Request, 'session-1', 3, Reason));
end;

procedure TDebugProtocolTests.UnknownVerbRefusesNamingTheVerb;
var
  Decoded: TTyDebugRequest;
  Reason: string;
begin
  AssertFalse('an unknown verb refuses',
    TTyDebugProtocol.DecodeRequest(
      '{"kind":"explode","id":7,"session":"session-1","epoch":3,"process":11,"thread":13,"frame":17,"payload":"","payloadisfile":false}',
      Decoded, Reason));
  AssertTrue('the refusal names the verb', Pos('explode', Reason) > 0);
end;

procedure TDebugProtocolTests.LargePayloadRequiresFileReference;
begin
  AssertFalse('a small payload stays inline',
    TTyDebugProtocol.PayloadUsesFile(4096));
  AssertTrue('a large payload requires a file',
    TTyDebugProtocol.PayloadUsesFile(4097));
end;

procedure TDebugProtocolTests.TheSteppingAndBreakpointVerbsRoundTripByName;
const
  Names: array[0..4] of string = ('pause', 'step-over', 'step-into',
    'step-out', 'breakpoints');
  Verbs: array[0..4] of TTyDebugVerb = (dbgPause, dbgStepOver, dbgStepInto,
    dbgStepOut, dbgBreakpoints);
var
  Decoded: TTyDebugRequest;
  Index: Integer;
  Line, Reason: string;
  Request: TTyDebugRequest;
begin
  for Index := 0 to High(Verbs) do
  begin
    Request := Default(TTyDebugRequest);
    Request.Verb := Verbs[Index];
    Line := TTyDebugProtocol.EncodeRequest(Request);
    AssertTrue(Names[Index] + ' is named on the wire: ' + Line,
      Pos('"kind" : "' + Names[Index] + '"', Line) > 0);
    AssertTrue(Names[Index] + ' decodes',
      TTyDebugProtocol.DecodeRequest(Line, Decoded, Reason));
    AssertTrue(Names[Index] + ' survives', Decoded.Verb = Verbs[Index]);
  end;
end;

procedure TDebugProtocolTests.AnEventResponseRoundTrips;
var
  Decoded, Response: TTyDebugResponse;
  Line, Reason: string;
begin
  Response := Default(TTyDebugResponse);
  Response.Outcome := dbgOk;
  Response.Event := dbeStopped;
  Response.StopEpoch := 4;
  Line := TTyDebugProtocol.EncodeResponse(Response);
  AssertTrue('the event is named on the wire: ' + Line,
    Pos('"event" : "stopped"', Line) > 0);
  AssertTrue('it decodes', TTyDebugProtocol.DecodeResponse(Line, Decoded,
    Reason));
  AssertTrue('a stop survives', Decoded.Event = dbeStopped);
  Response.Event := dbeExited;
  AssertTrue('an exit decodes', TTyDebugProtocol.DecodeResponse(
    TTyDebugProtocol.EncodeResponse(Response), Decoded, Reason));
  AssertTrue('an exit survives', Decoded.Event = dbeExited);
  Response.Event := dbeBreakpoints;
  Line := TTyDebugProtocol.EncodeResponse(Response);
  AssertTrue('breakpoint states are named on the wire: ' + Line,
    Pos('"event" : "breakpoints"', Line) > 0);
  AssertTrue('they decode', TTyDebugProtocol.DecodeResponse(Line, Decoded,
    Reason));
  AssertTrue('and survive', Decoded.Event = dbeBreakpoints);
  Response.Event := dbeNone;
  AssertTrue('an answer decodes', TTyDebugProtocol.DecodeResponse(
    TTyDebugProtocol.EncodeResponse(Response), Decoded, Reason));
  AssertTrue('an answer is no event', Decoded.Event = dbeNone);
end;

initialization
  RegisterTest(TDebugProtocolTests);

end.
