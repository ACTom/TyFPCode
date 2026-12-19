program target;

{$mode objfpc}{$H+}

uses
  SysUtils;

type
  TPoint3 = record
    X, Y, Z: Integer;
  end;

var
  Counter: Integer;

function Add(A, B: Integer): Integer;
begin
  Result := A + B;
end;

procedure Work(const AText: string; ACount: Integer);
var
  Total: Integer;
  Point: TPoint3;
  Long: string;
begin
  Long := StringOfChar('x', 10000);
  Point.X := 1;
  Point.Y := 2;
  Point.Z := 3;
  Total := Add(ACount, Length(AText));
  WriteLn(AText, ' ', Total, ' ', Point.Y);

  Counter := Total + Length(Long) - Length(Long);
end;

procedure Spin;
begin
  while Counter >= 0 do
    Sleep(20);
end;

procedure Raiser;
begin
  raise EConvertError.Create('boom from Raiser');
end;

begin
  if ParamStr(1) = 'spin' then
    Spin
  else if ParamStr(1) = 'raise' then
    Raiser
  else if ParamStr(1) = 'crash' then
    PInteger(nil)^ := 1;
  Work('hello', 5);
  WriteLn('done');
end.
