program steps;

{$mode objfpc}{$H+}

uses
  SysUtils;

type
  EFirst = class(Exception);
  ESecond = class(Exception);

procedure Texts;
var
  Text: string;
begin
  Text := IntToStr(ParamCount);
  WriteLn('texts ', Text);
end;

procedure Plain;
begin
  try
    WriteLn('plain body');
  finally
    WriteLn('plain end');
  end;
  WriteLn('plain after');
end;

procedure Leaves;
begin
  try
    WriteLn('leaves body');
    if ParamCount = 0 then
      Exit;
  finally
    WriteLn('leaves end');
  end;
  WriteLn('not here');
end;

procedure Throws(const AText: string);
begin
  raise ESecond.Create(AText);
end;

procedure Passes;
var
  Text: string;
begin
  Text := 'deep ' + IntToStr(ParamCount);
  try
    Throws(Text);
  finally
    WriteLn('passes end');
  end;
end;

procedure Catches;
begin
  try
    Passes;
  except
    on E: EFirst do
      WriteLn('wrong');
    on E: ESecond do
      WriteLn('caught ', E.Message);
  end;
  WriteLn('catches after');
end;

procedure Swallows(ADepth: Integer);
begin
  try
    if ADepth > 0 then
      Swallows(ADepth - 1)
    else
      raise EFirst.Create('inner');
    WriteLn('depth ', ADepth);
  except
    WriteLn('swallowed at ', ADepth);
  end;
end;

procedure Again;
begin
  try
    try
      Throws('again');
    except
      WriteLn('once');
      raise;
    end;
  except
    WriteLn('twice');
  end;
end;

procedure Divides;
var
  Zero: Integer;
begin
  Zero := ParamCount;
  try
    WriteLn(10 div Zero);
  except
    WriteLn('no division');
  end;
end;

procedure Nests(const AText: string);
var
  Whole: string;

  procedure Inner(ACount: Integer);
  begin
    try
      Whole := Whole + IntToStr(ACount);
    finally
      WriteLn('inner end ', Whole);
    end;
  end;

  procedure Last;
  begin
    WriteLn('last ', Whole);
  end;

begin
  Whole := AText;
  try
    Inner(1);
    Last;
  finally
    WriteLn('nests end ', Whole);
  end;
end;

begin
  Texts;
  Plain;
  Leaves;
  Catches;
  Swallows(2);
  Again;
  Divides;
  Nests('n');
  WriteLn('end');
end.
