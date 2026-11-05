unit tyfpcode.testadapter.engine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  TestProtocolName = 'tyfpcode-test';
  TestProtocolVersion = 1;
  TestProtocolLineTerminator = #10;

type
  TTyTestAdapterEngine = class
  public
    function ListLine: string;
    function RunLines(const AFilter: string): string;
    function HandleLine(const ALine: string): string;
  end;

implementation

function TTyTestAdapterEngine.ListLine: string;
begin
  Result :=
    'LIST <tests><test name="TMathTests.Adds"/>' +
    '<test name="TMathTests.Divides"/></tests>';
end;

function TTyTestAdapterEngine.RunLines(const AFilter: string): string;
begin
  if AFilter = 'TMathTests.Divides' then
    Exit('RESULT TMathTests.Divides=failed');
  if AFilter = 'TMathTests.Adds' then
    Exit('RESULT TMathTests.Adds=passed');
  if AFilter <> '' then
    Exit('RESULT ' + AFilter + '=passed');
  Result :=
    'RESULT TMathTests.Adds=passed' + #10 +
    'RESULT TMathTests.Divides=failed';
end;

function TTyTestAdapterEngine.HandleLine(const ALine: string): string;
var
  Trimmed: string;
begin
  Trimmed := Trim(ALine);
  if Trimmed = 'LIST' then
    Exit(ListLine);
  if Trimmed = 'RUN' then
    Exit(RunLines(''));
  if Copy(Trimmed, 1, Length('RUN ')) = 'RUN ' then
    Exit(RunLines(Copy(Trimmed, Length('RUN ') + 1, Length(Trimmed))));
  if Trimmed = 'QUIT' then
    Exit('');
  Result := 'ERROR unknown test command and was refused.';
end;

end.
