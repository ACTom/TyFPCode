program greeting;

{$mode objfpc}{$H+}

uses
  SysUtils;

var
  Index: Integer;

begin
  WriteLn('TyFPCode sample program');
  for Index := 1 to 3 do
    WriteLn(Format('  line %d of 3', [Index]));
  WriteLn('done');
end.
