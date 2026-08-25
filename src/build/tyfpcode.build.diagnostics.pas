unit tyfpcode.build.diagnostics;

{$mode objfpc}{$H+}
{$modeswitch advancedrecords}

interface

type
  TCompilerDiagnosticSeverity =
    (cdsHint, cdsNote, cdsWarning, cdsError, cdsFatal);

  TCompilerDiagnostic = record
    FileName: string;
    Line: Integer;
    Column: Integer;
    Severity: TCompilerDiagnosticSeverity;
    MessageText: string;
    RawLine: string;
  end;

  TCompilerDiagnosticParser = class
  public
    class function TryParse(const ALine: string;
      out ADiagnostic: TCompilerDiagnostic): Boolean; static;
  end;

implementation

uses
  SysUtils;

procedure ClearDiagnostic(out ADiagnostic: TCompilerDiagnostic);
begin
  ADiagnostic.FileName := '';
  ADiagnostic.Line := 0;
  ADiagnostic.Column := 0;
  ADiagnostic.Severity := cdsHint;
  ADiagnostic.MessageText := '';
  ADiagnostic.RawLine := '';
end;

function TrySeverityAt(const ALine: string; AStart: Integer;
  out ASeverity: TCompilerDiagnosticSeverity;
  out AMessageStart: Integer): Boolean;
const
  Names: array[TCompilerDiagnosticSeverity] of string =
    ('Hint: ', 'Note: ', 'Warning: ', 'Error: ', 'Fatal: ');
var
  Severity: TCompilerDiagnosticSeverity;
begin
  for Severity := Low(TCompilerDiagnosticSeverity) to
    High(TCompilerDiagnosticSeverity) do
    if Copy(ALine, AStart, Length(Names[Severity])) = Names[Severity] then
    begin
      ASeverity := Severity;
      AMessageStart := AStart + Length(Names[Severity]);
      Exit(True);
    end;
  Result := False;
end;

function TryPositiveInteger(const AText: string; out AValue: Integer): Boolean;
var
  I: Integer;
begin
  Result := AText <> '';
  if not Result then
    Exit;
  for I := 1 to Length(AText) do
    if not (AText[I] in ['0'..'9']) then
      Exit(False);
  Result := TryStrToInt(AText, AValue) and (AValue > 0);
end;

class function TCompilerDiagnosticParser.TryParse(const ALine: string;
  out ADiagnostic: TCompilerDiagnostic): Boolean;
var
  ClosePosition, OpenPosition, CommaPosition, MessageStart: Integer;
  LocationText, LineText, ColumnText, FileName, MessageText: string;
  LineNumber, ColumnNumber: Integer;
  Severity: TCompilerDiagnosticSeverity;
begin
  ClearDiagnostic(ADiagnostic);
  Result := False;
  for ClosePosition := 2 to Length(ALine) - 2 do
  begin
    if (ALine[ClosePosition] <> ')') or
      (ALine[ClosePosition + 1] <> ' ') then
      Continue;
    if not TrySeverityAt(ALine, ClosePosition + 2, Severity, MessageStart) then
      Continue;
    MessageText := Copy(ALine, MessageStart, MaxInt);
    if MessageText = '' then
      Continue;

    for OpenPosition := ClosePosition - 1 downto 2 do
      if ALine[OpenPosition] = '(' then
      begin
        LocationText := Copy(ALine, OpenPosition + 1,
          ClosePosition - OpenPosition - 1);
        CommaPosition := Pos(',', LocationText);
        if (CommaPosition = 0) or
          (Pos(',', Copy(LocationText, CommaPosition + 1, MaxInt)) > 0) then
          Continue;
        LineText := Copy(LocationText, 1, CommaPosition - 1);
        ColumnText := Copy(LocationText, CommaPosition + 1, MaxInt);
        if not TryPositiveInteger(LineText, LineNumber) or
          not TryPositiveInteger(ColumnText, ColumnNumber) then
          Continue;
        FileName := Copy(ALine, 1, OpenPosition - 1);
        if FileName = '' then
          Continue;

        ADiagnostic.FileName := FileName;
        ADiagnostic.Line := LineNumber;
        ADiagnostic.Column := ColumnNumber;
        ADiagnostic.Severity := Severity;
        ADiagnostic.MessageText := MessageText;
        ADiagnostic.RawLine := ALine;
        Exit(True);
      end;
  end;
end;

end.
