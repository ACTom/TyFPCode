program loop;
{$mode objfpc}{$H+}
uses SysUtils;
var I: Integer;
begin
  I := 0;
  while True do
  begin
    WriteLn(Format('tick %d', [I]));
    Inc(I);
    Sleep(500);
  end;
end.
