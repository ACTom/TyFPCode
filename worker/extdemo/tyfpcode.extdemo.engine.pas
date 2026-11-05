unit tyfpcode.extdemo.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  ExtDemoProtocolName = 'tyfpcode-ext';
  ExtDemoProtocolVersion = 1;
  ExtDemoLineTerminator = #10;

type
  TTyExtDemoEngine = class
  public
    function HelloLine(const AExtensionId, AHostSession: string): string;
    function LeaseLine(const AExtensionId, AHostSession: string): string;
    function HandleLine(const ALine: string): string;
  end;

implementation

function TTyExtDemoEngine.HelloLine(const AExtensionId,
  AHostSession: string): string;
begin
  Result := 'HELLO ' + AExtensionId + ' ' + AHostSession + ' 1.0';
end;

function TTyExtDemoEngine.LeaseLine(const AExtensionId,
  AHostSession: string): string;
begin
  Result := 'LEASE ' + AExtensionId + ' ' + AHostSession;
end;

function TTyExtDemoEngine.HandleLine(const ALine: string): string;
var
  Trimmed: string;
begin
  Trimmed := Trim(ALine);
  if Copy(Trimmed, 1, 6) = 'HELLO ' then
    Exit('HELLO-ACK ' + Copy(Trimmed, 7, Length(Trimmed)));
  if Copy(Trimmed, 1, 9) = 'NEGOTIATE ' then
    Exit('LEASE demo-ext host-1');
  if Trimmed = 'ACTIVATE' then
    Exit('ACTIVATED demo-ext');
  if Copy(Trimmed, 1, 8) = 'COMMAND ' then
    Exit('RESULT ' + Copy(Trimmed, 9, Length(Trimmed)) + '=ok');
  if Trimmed = 'VIEW' then
    Exit('VIEW text demo-view generation=1');
  if Copy(Trimmed, 1, 9) = 'PROVIDER ' then
    Exit('PROVIDER-ANSWER ' + Copy(Trimmed, 10, Length(Trimmed)));
  if (Trimmed = 'QUIT') or (Trimmed = 'STOP') then
    Exit('');
  Result := 'ERROR unknown extension command and was refused.';
end;

end.
