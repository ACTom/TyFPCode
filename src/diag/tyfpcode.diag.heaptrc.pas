unit tyfpcode.diag.heaptrc;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyHeapLeakGroup = record
    Stack: string;
    Calls: Integer;
    Bytes: Int64;
  end;

  TTyHeapTrcReport = class
  private
    FDiagnostics: array of string;
    FGroups: array of TTyHeapLeakGroup;
    FGrowthBytes: Int64;
    FRaw: string;
    function IndexOfStack(const AStack: string): Integer;
  public
    procedure NoteLeak(ABlockBytes: Int64; const AStack: string);
    procedure NoteProcessGrowth(ABlockBytes: Int64);
    procedure NoteInvalidFree(const AStack, ASourceSpan: string);
    procedure AppendRaw(const ALine: string);
    function LeakGroupCount: Integer;
    function LeakGroupStack(AIndex: Integer): string;
    function LeakGroupBytes(AIndex: Integer): Int64;
    function LeakGroupCalls(AIndex: Integer): Integer;
    function DiagnosticCount: Integer;
    function DiagnosticText(AIndex: Integer): string;
    function GrowthBytes: Int64;
    function RawText: string;
    function ClaimsObjectGraph: Boolean;
    function MeasurementClassForLeaks: string;
  end;

implementation

function TTyHeapTrcReport.IndexOfStack(const AStack: string): Integer;
var
  Index: Integer;
begin
  for Index := 0 to High(FGroups) do
    if FGroups[Index].Stack = AStack then
      Exit(Index);
  Result := -1;
end;

procedure TTyHeapTrcReport.NoteLeak(ABlockBytes: Int64;
  const AStack: string);
var
  At: Integer;
begin
  At := IndexOfStack(AStack);
  if At < 0 then
  begin
    At := Length(FGroups);
    SetLength(FGroups, At + 1);
    FGroups[At].Stack := AStack;
    FGroups[At].Calls := 0;
    FGroups[At].Bytes := 0;
  end;
  FGroups[At].Calls := FGroups[At].Calls + 1;
  FGroups[At].Bytes := FGroups[At].Bytes + ABlockBytes;
end;

procedure TTyHeapTrcReport.NoteProcessGrowth(ABlockBytes: Int64);
begin
  FGrowthBytes := FGrowthBytes + ABlockBytes;
end;

procedure TTyHeapTrcReport.NoteInvalidFree(const AStack,
  ASourceSpan: string);
var
  Slot: Integer;
begin
  Slot := Length(FDiagnostics);
  SetLength(FDiagnostics, Slot + 1);
  FDiagnostics[Slot] := 'invalid free at ' + AStack + ' ' + ASourceSpan;
end;

procedure TTyHeapTrcReport.AppendRaw(const ALine: string);
begin
  FRaw := FRaw + ALine + #10;
end;

function TTyHeapTrcReport.LeakGroupCount: Integer;
begin
  Result := Length(FGroups);
end;

function TTyHeapTrcReport.LeakGroupStack(AIndex: Integer): string;
begin
  Result := FGroups[AIndex].Stack;
end;

function TTyHeapTrcReport.LeakGroupBytes(AIndex: Integer): Int64;
begin
  Result := FGroups[AIndex].Bytes;
end;

function TTyHeapTrcReport.LeakGroupCalls(AIndex: Integer): Integer;
begin
  Result := FGroups[AIndex].Calls;
end;

function TTyHeapTrcReport.DiagnosticCount: Integer;
begin
  Result := Length(FDiagnostics);
end;

function TTyHeapTrcReport.DiagnosticText(AIndex: Integer): string;
begin
  Result := FDiagnostics[AIndex];
end;

function TTyHeapTrcReport.GrowthBytes: Int64;
begin
  Result := FGrowthBytes;
end;

function TTyHeapTrcReport.RawText: string;
begin
  Result := FRaw;
end;

function TTyHeapTrcReport.ClaimsObjectGraph: Boolean;
begin
  Result := False;
end;

function TTyHeapTrcReport.MeasurementClassForLeaks: string;
begin
  Result := 'leak-report';
end;

end.
