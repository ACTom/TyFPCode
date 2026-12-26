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
    procedure ThreadsRoundTrip;
    procedure AMoveRoundTrips;
    procedure VariablesKeepTheirLineBreaks;
    procedure ALineKeepsWhatItIs;
    procedure ClassesWithoutKnownPropertiesAreNamed;
    procedure AQuestionIsPlainTextToo;
    procedure WhatIsOpenedRoundTrips;
    procedure DeclaredPropertiesRoundTrip;
    procedure TheFirstLineIsAValue;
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

procedure TDebugPayloadTests.ThreadsRoundTrip;
var
  Decoded, Threads: TTyDebugThreads;
  Reason: string;
begin
  SetLength(Threads, 2);
  Threads[0].Number := 5000000000;
  Threads[0].Name := 'Loader';
  Threads[0].ClassName_ := 'TLoader';
  Threads[0].FunctionName := 'Execute';
  Threads[0].FileName := 'D:\work\loader.pas';
  Threads[0].Line := 52;
  Threads[0].IsOwn := True;
  Threads[1].Number := 7;
  Threads[1].IsMain := True;
  Threads[1].IsStopped := True;
  AssertTrue('threads decode: ' + Reason, DecodeDebugThreads(
    EncodeDebugThreads(Threads), Decoded, Reason));
  AssertEquals(2, Length(Decoded));
  AssertEquals(Int64(5000000000), Decoded[0].Number);
  AssertEquals('Loader', Decoded[0].Name);
  AssertEquals('TLoader', Decoded[0].ClassName_);
  AssertEquals('Execute', Decoded[0].FunctionName);
  AssertEquals('D:\work\loader.pas', Decoded[0].FileName);
  AssertEquals(52, Decoded[0].Line);
  AssertTrue('its own code', Decoded[0].IsOwn);
  AssertFalse('it is not the main one', Decoded[0].IsMain);
  AssertFalse('nor the stopped one', Decoded[0].IsStopped);
  AssertTrue('the other one is', Decoded[1].IsMain and
    Decoded[1].IsStopped and not Decoded[1].IsOwn);
end;

procedure TDebugPayloadTests.AMoveRoundTrips;
var
  Decoded, Move_: TTyDebugMove;
  Reason: string;
begin
  Move_.FileName := 'D:\work\loader.pas';
  Move_.Line := 52;
  Move_.CrossesTry := True;
  Move_.CrossesHandler := True;
  AssertTrue(DecodeDebugMove(EncodeDebugMove(Move_), Decoded, Reason));
  AssertEquals(Move_.FileName, Decoded.FileName);
  AssertEquals(52, Decoded.Line);
  AssertTrue(Decoded.CrossesTry);
  AssertTrue(Decoded.CrossesHandler);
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

procedure TDebugPayloadTests.ALineKeepsWhatItIs;
var
  Decoded, Lines: TTyDebugLines;
  Reason: string;
begin
  Lines := Default(TTyDebugLines);
  SetLength(Lines.Lines, 2);
  Lines.Lines[0].Name := 'Caption';
  Lines.Lines[0].Kind := dlkProperty;
  Lines.Lines[0].RealType := 'TSquare';
  Lines.Lines[0].Ancestors := ['TShape', 'TObject'];
  Lines.Lines[0].Expression := 'Sender.Caption';
  Lines.Lines[0].Number := 7;
  Lines.Lines[0].Count := 250;
  Lines.Lines[0].CanChange := True;
  Lines.Lines[1].Waits := True;
  Lines.Lines[1].Failed := True;
  AssertTrue('lines decode: ' + Reason, DecodeDebugLines(
    EncodeDebugLines(Lines), Decoded, Reason));
  AssertEquals(2, Length(Decoded.Lines));
  AssertTrue('its kind', Decoded.Lines[0].Kind = dlkProperty);
  AssertEquals('TSquare', Decoded.Lines[0].RealType);
  AssertEquals('TShape TObject', string.Join(' ',
    Decoded.Lines[0].Ancestors));
  AssertEquals('Sender.Caption', Decoded.Lines[0].Expression);
  AssertEquals(7, Decoded.Lines[0].Number);
  AssertEquals(250, Decoded.Lines[0].Count);
  AssertTrue('it can be changed', Decoded.Lines[0].CanChange);
  AssertFalse(Decoded.Lines[0].Waits or Decoded.Lines[0].Failed);
  AssertTrue('a plain line is a value', Decoded.Lines[1].Kind = dlkValue);
  AssertTrue(Decoded.Lines[1].Waits and Decoded.Lines[1].Failed);
  AssertFalse(Decoded.Lines[1].CanChange);
end;

procedure TDebugPayloadTests.ClassesWithoutKnownPropertiesAreNamed;
var
  Decoded, Lines: TTyDebugLines;
  Reason: string;
begin
  Lines := Default(TTyDebugLines);
  SetLength(Lines.Unknown, 1);
  Lines.Unknown[0].Name := 'TShape';
  Lines.Unknown[0].UnitName_ := 'shapes';
  AssertTrue(DecodeDebugLines(EncodeDebugLines(Lines), Decoded, Reason));
  AssertEquals(1, Length(Decoded.Unknown));
  AssertEquals('TShape', Decoded.Unknown[0].Name);
  AssertEquals('shapes', Decoded.Unknown[0].UnitName_);
end;

procedure TDebugPayloadTests.AQuestionIsPlainTextToo;
var
  Decoded, Question: TTyDebugQuestion;
  Reason: string;
begin
  Question.Expression := 'Items[1] = ''{''';
  Question.AsType := 'TShape';
  Question.Reads := True;
  Question.Calls := False;
  Question.Whole := True;
  AssertTrue(DecodeDebugQuestion(EncodeDebugQuestion(Question), Decoded,
    Reason));
  AssertEquals(Question.Expression, Decoded.Expression);
  AssertEquals('TShape', Decoded.AsType);
  AssertTrue(Decoded.Reads and not Decoded.Calls and Decoded.Whole);
  AssertTrue(DecodeDebugQuestion('Count + 1', Decoded, Reason));
  AssertEquals('Count + 1', Decoded.Expression);
  AssertFalse('and calls nothing', Decoded.Reads or Decoded.Calls);
end;

procedure TDebugPayloadTests.WhatIsOpenedRoundTrips;
var
  Decoded, Opening: TTyDebugOpening;
  Reason: string;
begin
  Opening := Default(TTyDebugOpening);
  Opening.Number := 12;
  Opening.First := 100;
  Opening.Count := 50;
  Opening.Again := True;
  SetLength(Opening.Chosen, 2);
  Opening.Chosen[0] := 3;
  Opening.Chosen[1] := 9;
  AssertTrue(DecodeDebugOpening(EncodeDebugOpening(Opening), Decoded,
    Reason));
  AssertEquals(12, Decoded.Number);
  AssertEquals(100, Decoded.First);
  AssertEquals(50, Decoded.Count);
  AssertTrue(Decoded.Again);
  AssertEquals(2, Length(Decoded.Chosen));
  AssertEquals(9, Decoded.Chosen[1]);
end;

procedure TDebugPayloadTests.DeclaredPropertiesRoundTrip;
var
  Declared, Decoded: TTyDebugDeclarations;
  Reason: string;
begin
  Declared := nil;
  SetLength(Declared, 2);
  Declared[0].ClassName_ := 'TShape';
  SetLength(Declared[0].Properties, 1);
  Declared[0].Properties[0].Name := 'Items';
  Declared[0].Properties[0].TypeName := 'Integer';
  Declared[0].Properties[0].Reader := 'GetItem';
  Declared[0].Properties[0].Writer := 'SetItem';
  Declared[0].Properties[0].IsIndexed := True;
  Declared[1].ClassName_ := 'TObject';
  AssertTrue(DecodeDebugDeclarations(EncodeDebugDeclarations(Declared),
    Decoded, Reason));
  AssertEquals('a class without any is told too', 2, Length(Decoded));
  AssertEquals('TObject', Decoded[1].ClassName_);
  AssertEquals(0, Length(Decoded[1].Properties));
  AssertEquals('Items', Decoded[0].Properties[0].Name);
  AssertEquals('Integer', Decoded[0].Properties[0].TypeName);
  AssertEquals('GetItem', Decoded[0].Properties[0].Reader);
  AssertEquals('SetItem', Decoded[0].Properties[0].Writer);
  AssertTrue(Decoded[0].Properties[0].IsIndexed);
end;

procedure TDebugPayloadTests.TheFirstLineIsAValue;
var
  Lines: TTyDebugLines;
  Reason: string;
  Value: TTyDebugValue;
begin
  Lines := Default(TTyDebugLines);
  SetLength(Lines.Lines, 1);
  Lines.Lines[0].Value := '42';
  Lines.Lines[0].TypeName := 'LongInt';
  AssertTrue(DecodeDebugValue(EncodeDebugLines(Lines), Value, Reason));
  AssertEquals('42', Value.Value);
  AssertEquals('LongInt', Value.TypeName);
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
  Breakpoints.Lines[0].Hits := 12;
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
  AssertEquals('and how often it was reached', 12, Decoded.Lines[0].Hits);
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
