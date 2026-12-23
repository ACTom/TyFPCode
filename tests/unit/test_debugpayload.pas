unit test_debugpayload;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.payload;

type
  TDebugPayloadTests = class(TTestCase)
  published
    procedure ALaunchRoundTrips;
    procedure AStopRoundTrips;
    procedure FramesRoundTripInOrder;
    procedure VariablesKeepTheirLineBreaks;
    procedure BreakpointStatesRoundTrip;
    procedure AValueAndAnExitCodeRoundTrip;
    procedure AMalformedPayloadIsATypedRefusal;
    procedure TextThatIsNotUtf8IsMadeSafe;
  end;

implementation

procedure TDebugPayloadTests.ALaunchRoundTrips;
var
  Decoded, Launch: TTyDebugLaunch;
  Reason: string;
begin
  Launch := Default(TTyDebugLaunch);
  Launch.ExecutablePath := 'C:\My Programs\app.exe';
  Launch.Arguments := ['first argument', '--flag="quoted"'];
  Launch.WorkingDirectory := 'C:\My Programs';
  Launch.OutputPath := 'C:\Temp\app output.txt';
  Launch.Environment := ['LANG=de', 'EMPTY='];
  AssertTrue('a launch decodes: ' + Reason, DecodeDebugLaunch(
    EncodeDebugLaunch(Launch), Decoded, Reason));
  AssertEquals('the executable survives', Launch.ExecutablePath,
    Decoded.ExecutablePath);
  AssertEquals('both arguments survive', 2, Length(Decoded.Arguments));
  AssertEquals('one with spaces', 'first argument', Decoded.Arguments[0]);
  AssertEquals('one with quotes', '--flag="quoted"', Decoded.Arguments[1]);
  AssertEquals('the folder survives', Launch.WorkingDirectory,
    Decoded.WorkingDirectory);
  AssertEquals('the output file survives', Launch.OutputPath,
    Decoded.OutputPath);
  AssertEquals('so do the variables', 'LANG=de EMPTY=',
    string.Join(' ', Decoded.Environment));
end;

procedure TDebugPayloadTests.AStopRoundTrips;
var
  Decoded, Stop: TTyDebugStop;
  Reason: string;
begin
  Stop := Default(TTyDebugStop);
  Stop.Reason := dsrException;
  Stop.ThreadId := 4321;
  Stop.FileName := 'D:\work\unit one.pas';
  Stop.Line := 71;
  Stop.FunctionName := 'TFoo.Raiser';
  Stop.ExceptionText := 'EConvertError: "x" is not a number';
  AssertTrue('a stop decodes: ' + Reason, DecodeDebugStop(
    EncodeDebugStop(Stop), Decoded, Reason));
  AssertTrue('the reason survives', Decoded.Reason = dsrException);
  AssertEquals('the thread survives', Int64(4321), Decoded.ThreadId);
  AssertEquals('the file survives', Stop.FileName, Decoded.FileName);
  AssertEquals('the line survives', 71, Decoded.Line);
  AssertEquals('the routine survives', 'TFoo.Raiser', Decoded.FunctionName);
  AssertEquals('the exception survives', Stop.ExceptionText,
    Decoded.ExceptionText);
  AssertEquals('reasons are named', 'pause', DebugStopReasonName(dsrPause));
end;

procedure TDebugPayloadTests.FramesRoundTripInOrder;
var
  Decoded, Frames: TTyDebugFrames;
  Reason: string;
begin
  SetLength(Frames, 2);
  Frames[0].Index := 0;
  Frames[0].FunctionName := 'Add(1, 2)';
  Frames[0].FileName := 'D:\work\target.lpr';
  Frames[0].Line := 31;
  Frames[1].Index := 1;
  Frames[1].FunctionName := 'SYSUTILS_$$_SLEEP$LONGWORD';
  Frames[1].FileName := '';
  Frames[1].Line := 0;
  AssertTrue('frames decode: ' + Reason, DecodeDebugFrames(
    EncodeDebugFrames(Frames), Decoded, Reason));
  AssertEquals('both frames survive', 2, Length(Decoded));
  AssertEquals('the first is first', 'Add(1, 2)', Decoded[0].FunctionName);
  AssertEquals('with its line', 31, Decoded[0].Line);
  AssertEquals('a frame with no source keeps none', '', Decoded[1].FileName);
  AssertEquals('and its index', 1, Decoded[1].Index);
end;

procedure TDebugPayloadTests.VariablesKeepTheirLineBreaks;
var
  Decoded, Variables: TTyDebugVariables;
  Reason: string;
begin
  SetLength(Variables, 2);
  Variables[0].Name := 'AText';
  Variables[0].TypeName := 'AnsiString';
  Variables[0].Value := '''hello''';
  Variables[0].IsParameter := True;
  Variables[1].Name := 'P';
  Variables[1].TypeName := 'TPoint3';
  Variables[1].Value := 'TPoint3 (X = 1;'#13#10'Y = 2)';
  AssertTrue('variables decode: ' + Reason, DecodeDebugVariables(
    EncodeDebugVariables(Variables), Decoded, Reason));
  AssertEquals('both survive', 2, Length(Decoded));
  AssertTrue('a parameter stays one', Decoded[0].IsParameter);
  AssertFalse('a local stays one', Decoded[1].IsParameter);
  AssertEquals('a value keeps its line break', Variables[1].Value,
    Decoded[1].Value);
  AssertEquals('and its type', 'TPoint3', Decoded[1].TypeName);
end;

procedure TDebugPayloadTests.BreakpointStatesRoundTrip;
var
  Decoded, Breakpoints: TTyDebugBreakpointSet;
  Reason: string;
begin
  Breakpoints := Default(TTyDebugBreakpointSet);
  Breakpoints.FileName := 'D:\work\target.lpr';
  SetLength(Breakpoints.Lines, 3);
  Breakpoints.Lines[0].Line := 64;
  Breakpoints.Lines[0].State := dbsVerified;
  Breakpoints.Lines[1].Line := 35;
  Breakpoints.Lines[1].State := dbsFailed;
  Breakpoints.Lines[2].Line := 90;
  Breakpoints.Lines[2].State := dbsPending;
  AssertTrue('breakpoints decode: ' + Reason, DecodeDebugBreakpointSet(
    EncodeDebugBreakpointSet(Breakpoints), Decoded, Reason));
  AssertEquals('the file survives', Breakpoints.FileName, Decoded.FileName);
  AssertEquals('every line survives', 3, Length(Decoded.Lines));
  AssertEquals('in order', 35, Decoded.Lines[1].Line);
  AssertTrue('with its state', Decoded.Lines[1].State = dbsFailed);
  AssertTrue('a pending one stays pending', Decoded.Lines[2].State =
    dbsPending);
  AssertEquals('states are named', 'verified',
    DebugBreakpointStateName(dbsVerified));
end;

procedure TDebugPayloadTests.AValueAndAnExitCodeRoundTrip;
var
  Code: Integer;
  Decoded, Value: TTyDebugValue;
  Reason: string;
begin
  Value.Value := '''seven''';
  Value.TypeName := 'AnsiString';
  AssertTrue('a value decodes', DecodeDebugValue(EncodeDebugValue(Value),
    Decoded, Reason));
  AssertEquals('its text survives', '''seven''', Decoded.Value);
  AssertEquals('its type survives', 'AnsiString', Decoded.TypeName);
  AssertTrue('an exit code decodes', DecodeDebugExitCode(
    EncodeDebugExitCode(217), Code, Reason));
  AssertEquals('its number survives', 217, Code);
end;

procedure TDebugPayloadTests.AMalformedPayloadIsATypedRefusal;
var
  Frames: TTyDebugFrames;
  Reason: string;
  Stop: TTyDebugStop;
begin
  AssertFalse('text that is no JSON refuses',
    DecodeDebugStop('not json', Stop, Reason));
  AssertTrue('and says why: ' + Reason, Pos('debug payload', Reason) > 0);
  AssertFalse('an object where a list belongs refuses',
    DecodeDebugFrames('{"frames":{}}', Frames, Reason));
  AssertFalse('an empty text refuses', DecodeDebugStop('', Stop, Reason));
end;

procedure TDebugPayloadTests.TextThatIsNotUtf8IsMadeSafe;
var
  Decoded, Variables: TTyDebugVariables;
  Reason: string;
begin
  SetLength(Variables, 1);
  Variables[0].Name := 'Garbage';
  Variables[0].Value := 'ab'#$A7'cd'#$C3'' + #$A9;
  AssertTrue('it still decodes: ' + Reason, DecodeDebugVariables(
    EncodeDebugVariables(Variables), Decoded, Reason));
  AssertEquals('a byte that starts no character becomes a question mark, ' +
    'a whole character stays', 'ab?cd'#$C3#$A9, Decoded[0].Value);
  AssertEquals('a text that is already safe is left as it is', 'é',
    Utf8Safe('é'));
end;

initialization
  RegisterTest(TDebugPayloadTests);

end.
