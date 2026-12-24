program target;

{$mode objfpc}{$H+}

uses
  SysUtils;

type
  TPoint3 = record
    X, Y, Z: Integer;
  end;

type
  TColour = (coRed, coGreen, coBlue);
  TColours = set of TColour;
  EQuiet = class(EAbort);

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

procedure Loop;
var
  Index, Sum: Integer;
begin
  Sum := 0;
  for Index := 1 to 10 do
    Sum := Sum + Index;
  WriteLn('sum ', Sum);
end;

procedure Values;
var
  Colour: TColour;
  Colours: TColours;
  Count: Integer;
  Flag: Boolean;
  Letter: Char;
  Ratio: Double;
  Share: Single;
  Size: Byte;
  Text: string;
begin
  Colour := coRed;
  Colours := [coRed];
  Count := 1;
  Flag := False;
  Letter := 'a';
  Ratio := 0.5;
  Share := 0.25;
  Size := 7;
  Text := 'text';
  WriteLn(Colour, ' ', coBlue in Colours, ' ', Count, ' ', Flag, ' ',
    Letter, ' ', Ratio:0:2, ' ', Share:0:2, ' ', Size, ' ', Text);
end;

procedure Odd;
type
  TTight = bitpacked record
    First: 0..7;
    Second: 0..255;
    Third: 0..7;
  end;
var
  Digits: set of Byte;
  Letters: set of Char;
  Link, Other: PInteger;
  Mark: AnsiChar;
  Number: Integer;
  Tight: TTight;
begin
  Digits := [7];
  Letters := ['x'];
  Number := 5;
  Link := @Number;
  Other := @Counter;
  Mark := 'm';
  Tight.First := 1;
  Tight.Second := 2;
  Tight.Third := 3;
  Counter := Number;
  WriteLn('odd ', Link = nil, ' ', Link = Other, ' ', Number, ' ',
    3 in Digits, ' ', 7 in Digits, ' ', 'b' in Letters, ' ', Ord(Mark), ' ',
    Tight.First, Tight.Second, Tight.Third);
end;

procedure Quietly;
begin
  try
    raise EQuiet.Create('quiet');
  except
    on E: EAbort do
      WriteLn('caught ', E.Message);
  end;
  try
    raise EConvertError.Create('loud');
  except
    on E: EConvertError do
      WriteLn('caught ', E.Message);
  end;
end;

begin
  if ParamStr(1) = 'loop' then
    Loop
  else if ParamStr(1) = 'values' then
    Values
  else if ParamStr(1) = 'odd' then
    Odd
  else if ParamStr(1) = 'quiet' then
    Quietly
  else if ParamStr(1) = 'spin' then
    Spin
  else if ParamStr(1) = 'raise' then
    Raiser
  else if ParamStr(1) = 'crash' then
    PInteger(nil)^ := 1;
  Work('hello', 5);
  WriteLn('done');
end.
