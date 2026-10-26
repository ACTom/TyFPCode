unit tyfpcode.ext.mockbroker;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtMockBroker = class
  public
    function Answer(const ALine: string): string;
  end;

implementation

function TTyExtMockBroker.Answer(const ALine: string): string;
var
  Trimmed: string;
begin
  Trimmed := Trim(ALine);
  if Copy(Trimmed, 1, 6) = 'HELLO ' then
    Exit('HELLO-ACK ' + Copy(Trimmed, 7, Length(Trimmed)));
  if Copy(Trimmed, 1, 10) = 'NEGOTIATE ' then
    Exit('LEASE demo-ext host-1');
  if Copy(Trimmed, 1, 9) = 'ACTIVATE ' then
    Exit('ACTIVATED demo-ext');
  if Copy(Trimmed, 1, 8) = 'COMMAND ' then
    Exit('RESULT ' +
      Copy(Trimmed, 9, Pos(' ', Copy(Trimmed, 9, Length(Trimmed)) + ' ') - 1) +
      '=ok');
  if Copy(Trimmed, 1, 5) = 'VIEW ' then
    Exit('VIEW text demo-view generation=1');
  if Copy(Trimmed, 1, 9) = 'PROVIDER ' then
    Exit('PROVIDER-ANSWER ' +
      Copy(Trimmed, 10, Pos(' ', Copy(Trimmed, 10, Length(Trimmed)) + ' ') - 1));
  Result := 'ERROR unknown extension command and was refused.';
end;

end.
