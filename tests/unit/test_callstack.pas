unit test_callstack;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, tyfpcode.debug.payload,
  tyfpcode.debug.callstack;

type
  TCallStackTests = class(TTestCase)
  private
    FFrames: array[1..5] of TTyDebugFrames;
    FStack: TTyCallStack;
    FThreads: TTyDebugThreads;
    function FramesOf(AThread: Int64; out AFrames: TTyDebugFrames): Boolean;
    function Shown: string;
    procedure Frames(AThread: Integer; const ANames: array of string);
    procedure Look(AStopped: Int64 = 1; AChosen: Int64 = 1;
      AFrame: Integer = 0);
    procedure Toggle(const AKey: string; AIsOpen: Boolean);
    procedure Two;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OneThreadShowsOnlyItsFrames;
    procedure FramesAreShownBeforeTheThreadsAreKnown;
    procedure ThreadsHaveALineEach;
    procedure TheStoppedOneComesFirst;
    procedure TheOthersStandByName;
    procedure FramesOfAThreadAreAskedWhenItOpens;
    procedure ExternalCodeSharesALine;
    procedure AProgramWithoutSourceShowsItsFrames;
    procedure SystemThreadsShareALine;
    procedure WhatWasOpenStaysOpen;
    procedure TheChosenFrameIsMarked;
    procedure OnlyANewShapeCountsAsOne;
    procedure AThreadHasTheBestNameItCanGet;
    procedure NothingIsLeftAfterTheEnd;
  end;

implementation

procedure TCallStackTests.SetUp;
begin
  inherited SetUp;
  FStack := TTyCallStack.Create;
  FThreads := nil;
end;

procedure TCallStackTests.TearDown;
begin
  FreeAndNil(FStack);
  inherited TearDown;
end;

function TCallStackTests.FramesOf(AThread: Int64;
  out AFrames: TTyDebugFrames): Boolean;
begin
  AFrames := FFrames[AThread];
  Result := AFrames <> nil;
end;

procedure TCallStackTests.Frames(AThread: Integer;
  const ANames: array of string);
var
  Index: Integer;
begin
  SetLength(FFrames[AThread], Length(ANames));
  for Index := 0 to High(ANames) do
  begin
    FFrames[AThread][Index] := Default(TTyDebugFrame);
    FFrames[AThread][Index].Index := Index;
    FFrames[AThread][Index].FunctionName := ANames[Index];
    if ANames[Index][1] = '-' then
      Continue;
    FFrames[AThread][Index].FileName := 'D:\work\unit1.pas';
    FFrames[AThread][Index].Line := 10 + Index;
  end;
end;

procedure TCallStackTests.Look(AStopped, AChosen: Int64; AFrame: Integer);
begin
  FStack.Build(FThreads, AStopped, AChosen, AFrame, @FramesOf);
end;

procedure TCallStackTests.Two;
begin
  SetLength(FThreads, 2);
  FThreads[0].Number := 1;
  FThreads[0].IsMain := True;
  FThreads[0].IsOwn := True;
  FThreads[0].IsStopped := True;
  FThreads[1].Number := 2;
  FThreads[1].Name := 'Loader';
  FThreads[1].IsOwn := True;
  FThreads[1].FunctionName := 'Execute';
  FThreads[1].FileName := 'D:\work\unit2.pas';
  FThreads[1].Line := 52;
  Frames(1, ['A', 'B']);
end;

function TCallStackTests.Shown: string;

  procedure Show(AParent: Integer; const AIndent: string);
  var
    Index, Line: Integer;
  begin
    for Index := 0 to FStack.ChildrenOf(AParent) - 1 do
    begin
      Line := FStack.Child(AParent, Index);
      Result := Result + AIndent + FStack.Lines[Line].Name + '=' +
        FStack.Lines[Line].Place;
      if FStack.Lines[Line].IsChosen then
        Result := Result + '*';
      Result := Result + '|';
      if FStack.Lines[Line].IsOpen then
        Show(Line, AIndent + '>');
    end;
  end;

begin
  Result := '';
  Show(StackRoot, '');
end;

procedure TCallStackTests.Toggle(const AKey: string; AIsOpen: Boolean);
var
  Index: Integer;
begin
  for Index := 0 to High(FStack.Lines) do
    if FStack.Lines[Index].Name = AKey then
    begin
      FStack.SetOpen(Index, AIsOpen);
      Exit;
    end;
  Fail('there is no line ' + AKey);
end;

procedure TCallStackTests.OneThreadShowsOnlyItsFrames;
begin
  Two;
  FThreads[1].IsOwn := False;
  Look;
  AssertEquals('A=unit1.pas:10*|B=unit1.pas:11|', Shown);
end;

procedure TCallStackTests.FramesAreShownBeforeTheThreadsAreKnown;
begin
  Frames(1, ['A', 'B']);
  Look;
  AssertEquals('A=unit1.pas:10*|B=unit1.pas:11|', Shown);
end;

procedure TCallStackTests.ThreadsHaveALineEach;
begin
  Two;
  Look;
  AssertEquals('Main=stopped here|>A=unit1.pas:10*|>B=unit1.pas:11|' +
    'Loader=Execute  unit2.pas:52|', Shown);
end;

procedure TCallStackTests.TheStoppedOneComesFirst;
begin
  Two;
  Frames(2, ['C']);
  FThreads[0].IsStopped := False;
  FThreads[0].FunctionName := 'Run';
  FThreads[0].FileName := 'unit1.pas';
  FThreads[0].Line := 3;
  FThreads[1].IsStopped := True;
  Look(2, 2);
  AssertEquals('Loader=stopped here|>C=unit1.pas:10*|' +
    'Main=Run  unit1.pas:3|', Shown);
end;

procedure TCallStackTests.TheOthersStandByName;
begin
  Two;
  SetLength(FThreads, 4);
  FThreads[2] := FThreads[0];
  FThreads[3] := FThreads[1];
  FThreads[3].Number := 3;
  FThreads[3].Name := 'Checker';
  FThreads[0] := FThreads[1];
  FThreads[1] := FThreads[3];
  FThreads[1].Number := 4;
  FThreads[1].Name := 'watcher';
  Look(3, 3);
  AssertEquals('Checker=stopped here|Main=|Loader=Execute  unit2.pas:52|' +
    'watcher=Execute  unit2.pas:52|', StringReplace(Shown, '>...=|', '',
    [rfReplaceAll]));
end;

procedure TCallStackTests.FramesOfAThreadAreAskedWhenItOpens;
begin
  Two;
  Look;
  AssertEquals('nothing else is wanted', 0, Length(FStack.Wanted));
  Toggle('Loader', True);
  Look;
  AssertEquals(1, Length(FStack.Wanted));
  AssertEquals(Int64(2), FStack.Wanted[0]);
  AssertTrue(Shown, Pos('|>...=|', Shown) > 0);
  Frames(2, ['Execute']);
  Look;
  AssertEquals(0, Length(FStack.Wanted));
  AssertTrue(Shown, Pos('|>Execute=unit1.pas:10|', Shown) > 0);
end;

procedure TCallStackTests.ExternalCodeSharesALine;
begin
  Frames(1, ['-a', '-b', 'A', '-c', 'B', '-d', '-e', '-f']);
  Look(1, 1, 2);
  AssertEquals('[External Code]=2|A=unit1.pas:12*|-c=|B=unit1.pas:14|' +
    '[External Code]=3|', Shown);
  Toggle('[External Code]', True);
  Look(1, 1, 2);
  AssertEquals('[External Code]=2|>-a=|>-b=|A=unit1.pas:12*|-c=|' +
    'B=unit1.pas:14|[External Code]=3|', Shown);
end;

procedure TCallStackTests.AProgramWithoutSourceShowsItsFrames;
begin
  Frames(1, ['-a', '-b']);
  Look;
  AssertEquals('-a=*|-b=|', Shown);
end;

procedure TCallStackTests.SystemThreadsShareALine;
begin
  Two;
  SetLength(FThreads, 4);
  FThreads[2] := Default(TTyDebugThread);
  FThreads[2].Number := 3;
  FThreads[3] := Default(TTyDebugThread);
  FThreads[3].Number := 4;
  FThreads[3].Name := 'Pool';
  Look;
  AssertTrue(Shown, Pos('|System threads=2|', Shown) > 0);
  Toggle('System threads', True);
  Look;
  AssertTrue(Shown, Pos('|System threads=2|>Pool=|>Thread 3=|', Shown) > 0);
end;

procedure TCallStackTests.WhatWasOpenStaysOpen;
begin
  Two;
  Frames(2, ['Execute']);
  Look;
  Toggle('Loader', True);
  Toggle('Main', False);
  Look;
  AssertEquals('Main=stopped here|Loader=Execute  unit2.pas:52|' +
    '>Execute=unit1.pas:10|', Shown);
  Frames(1, ['X', 'Y', 'Z']);
  Look;
  AssertEquals('at the next stop too', 'Main=stopped here|' +
    'Loader=Execute  unit2.pas:52|>Execute=unit1.pas:10|', Shown);
end;

procedure TCallStackTests.TheChosenFrameIsMarked;
begin
  Two;
  Frames(2, ['Wait', 'Execute']);
  Look(1, 2, 1);
  AssertEquals('its thread opens', 'Main=stopped here|>A=unit1.pas:10|' +
    '>B=unit1.pas:11|Loader=Execute  unit2.pas:52|>Wait=unit1.pas:10|' +
    '>Execute=unit1.pas:11*|', Shown);
end;

procedure TCallStackTests.OnlyANewShapeCountsAsOne;
var
  Revision, Shape: Integer;
begin
  Two;
  Look;
  Shape := FStack.Shape;
  Revision := FStack.Revision;
  Look;
  AssertEquals('nothing is new', Revision, FStack.Revision);
  FFrames[1][0].Line := 12;
  Look;
  AssertEquals('a line moved', Shape, FStack.Shape);
  AssertTrue(FStack.Revision > Revision);
  Frames(1, ['A', 'B', 'C']);
  Look;
  AssertTrue('a frame came', FStack.Shape > Shape);
end;

procedure TCallStackTests.AThreadHasTheBestNameItCanGet;
begin
  Two;
  AssertEquals('Loader', NameOfOneThread(FThreads[1]));
  FThreads[1].Name := '';
  FThreads[1].ClassName_ := 'TLoader';
  AssertEquals('TLoader', NameOfOneThread(FThreads[1]));
  FThreads[1].ClassName_ := '';
  AssertEquals('Thread 2', NameOfOneThread(FThreads[1]));
  AssertEquals('Main', NameOfOneThread(FThreads[0]));
  Look;
  AssertEquals('Main', FStack.NameOfThread(1));
  AssertEquals('', FStack.NameOfThread(77));
end;

procedure TCallStackTests.NothingIsLeftAfterTheEnd;
begin
  Two;
  Look;
  FStack.Clear;
  AssertEquals('', Shown);
  AssertEquals(0, Length(FStack.Lines));
end;

initialization
  RegisterTest(TCallStackTests);
end.
