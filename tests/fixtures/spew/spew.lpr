program spew;

{$mode objfpc}{$H+}

uses
  SysUtils;

const
  SpewLineCount = 4096;

var
  Index: Integer;

begin
  for Index := 1 to SpewLineCount do
  begin
    WriteLn(StdOut, Format('TYFPCODE_SPEW_OUT %.6d', [Index]));
    WriteLn(StdErr, Format('TYFPCODE_SPEW_ERR %.6d', [Index]));
  end;
  Flush(StdOut);
  Flush(StdErr);
end.
