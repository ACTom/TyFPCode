unit tyfpcode.diagcollector.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  DiagProtocolName = 'tyfpcode-diag';
  DiagProtocolVersion = 1;
  DiagProtocolLineTerminator = #10;

type
  TTyDiagCollectorEngine = class
  public
    function StartLine: string;
    function SummaryLines: string;
    function HandleLine(const ALine: string): string;
  end;

implementation

function TTyDiagCollectorEngine.StartLine: string;
begin
  Result := 'STARTED sampling stub ready';
end;

function TTyDiagCollectorEngine.SummaryLines: string;
begin
  Result :=
    'SAMPLE cpu=10 mem=20' + #10 +
    'SUMMARY functions=2 hot=main';
end;

function TTyDiagCollectorEngine.HandleLine(const ALine: string): string;
var
  Trimmed: string;
begin
  Trimmed := Trim(ALine);
  if Trimmed = 'START' then
    Exit(StartLine);
  if Trimmed = 'SUMMARY' then
    Exit(SummaryLines);
  if Copy(Trimmed, 1, Length('MARK ')) = 'MARK ' then
    Exit('MARK ' + Copy(Trimmed, Length('MARK ') + 1, Length(Trimmed)));
  if (Trimmed = 'PAUSE') or (Trimmed = 'RESUME') or
    (Trimmed = 'STOP') or (Trimmed = 'QUIT') then
    Exit('');
  Result := 'ERROR unknown diagnostics command and was refused.';
end;

end.
