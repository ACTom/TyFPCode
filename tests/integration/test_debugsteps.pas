unit test_debugsteps;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.protocol,
  test_debugthreads;

type
  TDebugStepTests = class(TDebugThreadCase)
  private
    function After(const ASnippet: string; ALines: Integer): Integer;
    function Walked(AVerb: TTyDebugVerb; ACount: Integer): string;
    procedure StopAtExceptions(AStops: Boolean);
    procedure AssertPath(const AName: string; const ALines: array of Integer;
      AVerb: TTyDebugVerb = dbgStepOver);
  protected
    procedure SetUp; override;
  published
    procedure TheEndOfARoutineComesAfterItsLastLine;
    procedure AStepGoesThroughAFinallyBlock;
    procedure AStepIntoGoesThroughItToo;
    procedure LeavingATryBlockGoesThroughItsFinally;
    procedure SteppingOutDoesNotStopInItsFinally;
    procedure ARaiseGoesToTheNextFinallyAndToItsHandler;
    procedure ACallThatRaisesLandsInTheHandler;
    procedure AStepFromAnExceptionGoesToItsHandler;
    procedure WhatIsHandledDeeperDoesNotStop;
    procedure AnExceptionRaisedAgainGoesToTheNextHandler;
    procedure AFaultOfTheMachineIsFollowedToo;
    procedure VariablesAreThereInAFinallyBlock;
    procedure NestedRoutinesKeepTheirOwnBlocks;
    procedure TheFramesOfAFinallyBlockAreNamed;
    procedure SteppingOutOfAFinallyBlockLeavesTheRoutine;
    procedure SteppingOutAfterAnExitLeavesItToo;
  end;

implementation

uses
  tyfpcode.debug.payload;

procedure TDebugStepTests.SetUp;
begin
  inherited SetUp;
  FProgram := 'steps.lpr';
  FSource := FProgram;
end;

function TDebugStepTests.After(const ASnippet: string;
  ALines: Integer): Integer;
begin
  Result := LineOf(ASnippet) + ALines;
end;

procedure TDebugStepTests.StopAtExceptions(AStops: Boolean);
var
  Answer: TTyDebugResponse;
  Exceptions: TTyDebugExceptions;
begin
  Exceptions := Default(TTyDebugExceptions);
  Exceptions.Stop := AStops;
  AssertTrue(FHarness.Ask(dbgExceptions, EncodeDebugExceptions(Exceptions),
    Answer));
end;

function TDebugStepTests.Walked(AVerb: TTyDebugVerb;
  ACount: Integer): string;
begin
  Result := IntToStr(FStop.Line);
  while ACount > 0 do
  begin
    Go(AVerb);
    Result := Result + ' ' + IntToStr(FStop.Line);
    Dec(ACount);
  end;
end;

procedure TDebugStepTests.AssertPath(const AName: string;
  const ALines: array of Integer; AVerb: TTyDebugVerb);
var
  Expected: string;
  Line: Integer;
begin
  Expected := '';
  for Line in ALines do
    Expected := Trim(Expected + ' ' + IntToStr(Line));
  AssertEquals(AName, Expected, Walked(AVerb, High(ALines)));
end;

procedure TDebugStepTests.TheEndOfARoutineComesAfterItsLastLine;
begin
  StopAt(['WriteLn(''texts ''']);
  AssertPath('not back to begin', [LineOf('WriteLn(''texts '''),
    After('WriteLn(''texts ''', 1), After('  Texts;', 1)]);
end;

procedure TDebugStepTests.AStepGoesThroughAFinallyBlock;
begin
  StopAt(['plain body']);
  AssertPath('over', [LineOf('plain body'), LineOf('plain end'),
    After('plain end', 1), LineOf('plain after')]);
end;

procedure TDebugStepTests.AStepIntoGoesThroughItToo;
begin
  StopAt(['plain body']);
  AssertPath('into', [LineOf('plain body'), LineOf('plain end'),
    After('plain end', 1), LineOf('plain after')], dbgStepInto);
end;

procedure TDebugStepTests.LeavingATryBlockGoesThroughItsFinally;
begin
  StopAt(['      Exit;']);
  AssertPath('exit', [LineOf('      Exit;'), LineOf('leaves end'),
    After('leaves end', 1), After('not here', 1), After('  Leaves;', 1)]);
end;

procedure TDebugStepTests.SteppingOutDoesNotStopInItsFinally;
begin
  StopAt(['plain body']);
  Go(dbgStepOut);
  AssertEquals(After('  Plain;', 1), FStop.Line);
end;

procedure TDebugStepTests.ARaiseGoesToTheNextFinallyAndToItsHandler;
begin
  StopAt(['raise ESecond']);
  AssertPath('each block on the way', [LineOf('raise ESecond'),
    LineOf('passes end'), After('passes end', 1),
    LineOf('caught '), LineOf('catches after')]);
end;

procedure TDebugStepTests.ACallThatRaisesLandsInTheHandler;
begin
  StopAt(['    Passes;']);
  AssertPath('its own handler', [LineOf('    Passes;'),
    LineOf('caught '), LineOf('catches after')]);
end;

procedure TDebugStepTests.AStepFromAnExceptionGoesToItsHandler;
begin
  StopAt(['    Passes;']);
  StopAtExceptions(True);
  Go(dbgContinue);
  AssertEquals(Ord(dsrException), Ord(FStop.Reason));
  Go(dbgStepOver);
  AssertEquals(LineOf('passes end'), FStop.Line);
  AssertEquals(Ord(dsrStep), Ord(FStop.Reason));
  Go(dbgStepOver);
  Go(dbgStepOver);
  AssertEquals(LineOf('caught '), FStop.Line);
end;

procedure TDebugStepTests.WhatIsHandledDeeperDoesNotStop;
begin
  StopAt(['  Swallows(2)']);
  Go(dbgStepInto);
  while FStop.Line <> LineOf('Swallows(ADepth - 1)') do
    Go(dbgStepOver);
  Go(dbgStepOver);
  AssertEquals(LineOf('WriteLn(''depth '''), FStop.Line);
  AssertEquals('2', Local('ADepth', 0));
end;

procedure TDebugStepTests.AnExceptionRaisedAgainGoesToTheNextHandler;
begin
  StopAt(['Throws(''again'')']);
  AssertPath('both handlers', [LineOf('Throws(''again'')'),
    LineOf('WriteLn(''once'')'), LineOf('      raise;'),
    LineOf('WriteLn(''twice'')')]);
end;

procedure TDebugStepTests.AFaultOfTheMachineIsFollowedToo;
begin
  StopAt(['10 div Zero']);
  AssertPath('a division by zero', [LineOf('10 div Zero'),
    LineOf('no division')]);
end;

procedure TDebugStepTests.VariablesAreThereInAFinallyBlock;
begin
  StopAt(['raise ESecond']);
  Go(dbgStepOver);
  AssertEquals(LineOf('passes end'), FStop.Line);
  AssertEquals('''deep 0''', Local('Text', 0));
end;

procedure TDebugStepTests.NestedRoutinesKeepTheirOwnBlocks;
begin
  StopAt(['Whole := Whole + ']);
  AssertPath('out of the inner one', [LineOf('Whole := Whole + '),
    LineOf('inner end'), After('inner end', 1), After('inner end', 2),
    LineOf('    Last;'), LineOf('nests end'), After('nests end', 1),
    After('nests end', 2), LineOf('WriteLn(''end'')')]);
end;

procedure TDebugStepTests.TheFramesOfAFinallyBlockAreNamed;
var
  Frames: TTyDebugFrames;
begin
  StopAt(['passes end']);
  Frames := FramesOf(0);
  AssertEquals('Passes', Frames[0].FunctionName);
  AssertEquals(LineOf('passes end'), Frames[0].Line);
end;

procedure TDebugStepTests.SteppingOutOfAFinallyBlockLeavesTheRoutine;
begin
  StopAt(['plain end']);
  Go(dbgStepOut);
  AssertEquals(After('  Plain;', 1), FStop.Line);
end;

procedure TDebugStepTests.SteppingOutAfterAnExitLeavesItToo;
begin
  StopAt(['      Exit;']);
  Go(dbgStepOver);
  AssertEquals(LineOf('leaves end'), FStop.Line);
  Go(dbgStepOut);
  AssertEquals(After('  Leaves;', 1), FStop.Line);
end;

initialization
  RegisterTest(TDebugStepTests);
end.
