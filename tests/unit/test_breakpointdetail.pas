unit test_breakpointdetail;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type
  TBreakpointDetailTests = class(TTestCase)
  published
    procedure APlainBreakpointNeedsNoNote;
    procedure EveryPartComesBack;
    procedure AConditionMayHoldTheSeparator;
    procedure ABrokenNoteIsAPlainBreakpoint;
  end;

implementation

uses
  tyfpcode.debug.breakpointdetail;

function Detail(AEnabled: Boolean; const ACondition: string;
  APasses: Integer): TTyBreakpointDetail;
begin
  Result.Enabled := AEnabled;
  Result.Condition := ACondition;
  Result.PassCount := APasses;
end;

procedure TBreakpointDetailTests.APlainBreakpointNeedsNoNote;
begin
  AssertEquals('', WriteBreakpointDetail(PlainBreakpoint));
  AssertTrue('no note means it is on', ReadBreakpointDetail('').Enabled);
  AssertEquals('without a condition', '', ReadBreakpointDetail('').Condition);
  AssertEquals('and stops at once', 0, ReadBreakpointDetail('').PassCount);
end;

procedure TBreakpointDetailTests.EveryPartComesBack;
var
  Back: TTyBreakpointDetail;
begin
  Back := ReadBreakpointDetail(WriteBreakpointDetail(Detail(False,
    'Index > 2', 7)));
  AssertFalse('off', Back.Enabled);
  AssertEquals('Index > 2', Back.Condition);
  AssertEquals(7, Back.PassCount);
  AssertFalse('off alone', ReadBreakpointDetail(WriteBreakpointDetail(
    Detail(False, '', 0))).Enabled);
  AssertTrue('a condition alone leaves it on', ReadBreakpointDetail(
    WriteBreakpointDetail(Detail(True, 'A', 0))).Enabled);
end;

procedure TBreakpointDetailTests.AConditionMayHoldTheSeparator;
begin
  AssertEquals('Name = ''a|b''', ReadBreakpointDetail(WriteBreakpointDetail(
    Detail(True, 'Name = ''a|b''', 3))).Condition);
end;

procedure TBreakpointDetailTests.ABrokenNoteIsAPlainBreakpoint;
begin
  AssertTrue(ReadBreakpointDetail('nonsense').Enabled);
  AssertTrue(ReadBreakpointDetail('off|').Enabled);
  AssertEquals('no number', 0, ReadBreakpointDetail('|x|A').PassCount);
  AssertEquals('less than none', 0,
    ReadBreakpointDetail('|-4|A').PassCount);
  AssertEquals('the rest is kept', 'A',
    ReadBreakpointDetail('|x|A').Condition);
end;

initialization
  RegisterTest(TBreakpointDetailTests);
end.
