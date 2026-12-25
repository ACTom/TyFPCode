unit tyfpcode.debug.breakpointdetail;

{$mode objfpc}{$H+}

interface

type
  TTyBreakpointDetail = record
    Enabled: Boolean;
    Condition: string;
    PassCount: Integer;
  end;

const
  MostPasses = 1000000;

function PlainBreakpoint: TTyBreakpointDetail;
function ReadBreakpointDetail(const ANote: string): TTyBreakpointDetail;
function WriteBreakpointDetail(const ADetail: TTyBreakpointDetail): string;

implementation

uses
  SysUtils;

const
  DetailMark = '|';

function PlainBreakpoint: TTyBreakpointDetail;
begin
  Result.Enabled := True;
  Result.Condition := '';
  Result.PassCount := 0;
end;

function ReadBreakpointDetail(const ANote: string): TTyBreakpointDetail;
var
  First, Second: Integer;
begin
  Result := PlainBreakpoint;
  First := Pos(DetailMark, ANote);
  if First = 0 then
    Exit;
  Second := Pos(DetailMark, Copy(ANote, First + 1, MaxInt)) + First;
  if Second = First then
    Exit;
  Result.Enabled := Copy(ANote, 1, First - 1) <> 'off';
  if not TryStrToInt(Copy(ANote, First + 1, Second - First - 1),
    Result.PassCount) or (Result.PassCount < 0) then
    Result.PassCount := 0;
  Result.Condition := Copy(ANote, Second + 1, MaxInt);
end;

function WriteBreakpointDetail(const ADetail: TTyBreakpointDetail): string;
begin
  Result := '';
  if ADetail.Enabled and (ADetail.Condition = '') and
    (ADetail.PassCount = 0) then
    Exit;
  if not ADetail.Enabled then
    Result := 'off';
  Result := Result + DetailMark + IntToStr(ADetail.PassCount) + DetailMark +
    ADetail.Condition;
end;

end.
