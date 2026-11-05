unit tyfpcode.ext.inspector;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyExtTraceRow = record
    Direction: string;
    Session: string;
    Line: string;
    Generation: Int64;
    AtMs: Int64;
  end;

  TTyExtInspector = class
  private
    FRows: array of TTyExtTraceRow;
    function RedactLine(const ALine: string): string;
  public
    procedure RecordLine(const ADirection, ASession, ALine: string;
      AGeneration, ANowMs: Int64);
    function RowCount: Integer;
    function RowDisplay(AIndex: Integer): string;
    function FilteredCount(const ASession: string): Integer;
    function FilteredText(const ASession: string): string;
    function TimingSummary: string;
  end;

implementation

function TTyExtInspector.RedactLine(const ALine: string): string;
var
  EqualsAt, EndAt: Integer;
  Lower: string;
begin
  Lower := LowerCase(ALine);
  if (Pos('secret', Lower) = 0) and (Pos('token', Lower) = 0) and
    (Pos('password', Lower) = 0) and (Pos('bearer', Lower) = 0) then
    Exit(ALine);
  EqualsAt := Pos('=', ALine);
  if EqualsAt = 0 then
    Exit(ALine + ' [redacted]');
  EndAt := EqualsAt + 1;
  while (EndAt <= Length(ALine)) and
    not (ALine[EndAt] in [' ', #9, ';', ',']) do
    Inc(EndAt);
  Result := Copy(ALine, 1, EqualsAt) + '***' +
    Copy(ALine, EndAt, Length(ALine));
end;

procedure TTyExtInspector.RecordLine(const ADirection, ASession,
  ALine: string; AGeneration, ANowMs: Int64);
var
  Slot: Integer;
begin
  Slot := Length(FRows);
  SetLength(FRows, Slot + 1);
  FRows[Slot].Direction := ADirection;
  FRows[Slot].Session := ASession;
  FRows[Slot].Line := ALine;
  FRows[Slot].Generation := AGeneration;
  FRows[Slot].AtMs := ANowMs;
end;

function TTyExtInspector.RowCount: Integer;
begin
  Result := Length(FRows);
end;

function TTyExtInspector.RowDisplay(AIndex: Integer): string;
begin
  if (AIndex < 0) or (AIndex >= Length(FRows)) then
    Exit('');
  Result := FRows[AIndex].Direction + ' ' + FRows[AIndex].Session +
    ' g' + IntToStr(FRows[AIndex].Generation) + ' ' +
    RedactLine(FRows[AIndex].Line);
end;

function TTyExtInspector.FilteredCount(const ASession: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FRows) do
    if FRows[Index].Session = ASession then
      Inc(Result);
end;

function TTyExtInspector.FilteredText(const ASession: string): string;
var
  Index: Integer;
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    for Index := 0 to High(FRows) do
      if FRows[Index].Session = ASession then
        Lines.Add(RowDisplay(Index));
    Result := Lines.Text;
  finally
    Lines.Free;
  end;
end;

function TTyExtInspector.TimingSummary: string;
var
  Index: Integer;
  Latest, Earliest: Int64;
begin
  if Length(FRows) = 0 then
    Exit('rows=0 duration=0ms');
  Earliest := FRows[0].AtMs;
  Latest := FRows[0].AtMs;
  for Index := 1 to High(FRows) do
  begin
    if FRows[Index].AtMs < Earliest then
      Earliest := FRows[Index].AtMs;
    if FRows[Index].AtMs > Latest then
      Latest := FRows[Index].AtMs;
  end;
  Result := 'rows=' + IntToStr(Length(FRows)) + ' duration=' +
    IntToStr(Latest - Earliest) + 'ms';
end;

end.
