program loop;

{$mode objfpc}{$H+}

uses
  SysUtils;

const
  LoopIntervalMs = 25;

var
  Index: Integer;

begin
  Index := 0;
  while True do
  begin
    Inc(Index);
    WriteLn(StdOut, Format('TYFPCODE_LOOP %.6d', [Index]));
    Flush(StdOut);
    Sleep(LoopIntervalMs);
  end;
end.
