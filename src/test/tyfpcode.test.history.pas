unit tyfpcode.test.history;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyTestHistoryEntry = record
    TestId: string;
    BuildContext: string;
    Fingerprint: string;
    Result: string;
    DurationMs: Int64;
  end;

  TTyTestHistory = class
  private
    FEntries: array of TTyTestHistoryEntry;
    function Matches(AIndex: Integer; const ATestId, ABuildContext,
      AFingerprint: string): Boolean;
    function CountFor(const ATestId, ABuildContext,
      AFingerprint: string): Integer;
    function PassesFor(const ATestId, ABuildContext,
      AFingerprint: string): Integer;
    function FailsFor(const ATestId, ABuildContext,
      AFingerprint: string): Integer;
  public
    procedure NoteResult(const ATestId, ABuildContext, AFingerprint,
      AResult: string; ADurationMs: Int64);
    function ResultCount(const ATestId, ABuildContext,
      AFingerprint: string): Integer;
    function ResultAt(const ATestId, ABuildContext, AFingerprint: string;
      AIndex: Integer): string;
    function DurationAt(const ATestId, ABuildContext,
      AFingerprint: string; AIndex: Integer): Int64;
    function PassCount(const ATestId, ABuildContext,
      AFingerprint: string): Integer;
    function ConsecutiveFailures(const ATestId, ABuildContext,
      AFingerprint: string): Integer;
    function AverageDuration(const ATestId, ABuildContext,
      AFingerprint: string): Int64;
    function PassRatePercent(const ATestId, ABuildContext,
      AFingerprint: string): Integer;
    function IsFlaky(const ATestId, ABuildContext,
      AFingerprint: string): Boolean;
    function IsProvenStable(const ATestId, ABuildContext,
      AFingerprint: string): Boolean;
  end;

implementation

function TTyTestHistory.Matches(AIndex: Integer; const ATestId,
  ABuildContext, AFingerprint: string): Boolean;
begin
  Result := (FEntries[AIndex].TestId = ATestId) and
    (FEntries[AIndex].BuildContext = ABuildContext) and
    (FEntries[AIndex].Fingerprint = AFingerprint);
end;

function TTyTestHistory.CountFor(const ATestId, ABuildContext,
  AFingerprint: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FEntries) do
    if Matches(Index, ATestId, ABuildContext, AFingerprint) then
      Inc(Result);
end;

function TTyTestHistory.PassesFor(const ATestId, ABuildContext,
  AFingerprint: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FEntries) do
    if Matches(Index, ATestId, ABuildContext, AFingerprint) and
      (FEntries[Index].Result = 'passed') then
      Inc(Result);
end;

function TTyTestHistory.FailsFor(const ATestId, ABuildContext,
  AFingerprint: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := 0 to High(FEntries) do
    if Matches(Index, ATestId, ABuildContext, AFingerprint) and
      ((FEntries[Index].Result = 'failed') or
      (FEntries[Index].Result = 'error')) then
      Inc(Result);
end;

procedure TTyTestHistory.NoteResult(const ATestId, ABuildContext,
  AFingerprint, AResult: string; ADurationMs: Int64);
var
  Slot: Integer;
begin
  Slot := Length(FEntries);
  SetLength(FEntries, Slot + 1);
  FEntries[Slot].TestId := ATestId;
  FEntries[Slot].BuildContext := ABuildContext;
  FEntries[Slot].Fingerprint := AFingerprint;
  FEntries[Slot].Result := AResult;
  FEntries[Slot].DurationMs := ADurationMs;
end;

function TTyTestHistory.ResultCount(const ATestId, ABuildContext,
  AFingerprint: string): Integer;
begin
  Result := CountFor(ATestId, ABuildContext, AFingerprint);
end;

function TTyTestHistory.ResultAt(const ATestId, ABuildContext,
  AFingerprint: string; AIndex: Integer): string;
var
  Index, Seen: Integer;
begin
  Seen := -1;
  for Index := 0 to High(FEntries) do
    if Matches(Index, ATestId, ABuildContext, AFingerprint) then
    begin
      Inc(Seen);
      if Seen = AIndex then
        Exit(FEntries[Index].Result);
    end;
  Result := '';
end;

function TTyTestHistory.DurationAt(const ATestId, ABuildContext,
  AFingerprint: string; AIndex: Integer): Int64;
var
  Index, Seen: Integer;
begin
  Seen := -1;
  for Index := 0 to High(FEntries) do
    if Matches(Index, ATestId, ABuildContext, AFingerprint) then
    begin
      Inc(Seen);
      if Seen = AIndex then
        Exit(FEntries[Index].DurationMs);
    end;
  Result := 0;
end;

function TTyTestHistory.PassCount(const ATestId, ABuildContext,
  AFingerprint: string): Integer;
begin
  Result := PassesFor(ATestId, ABuildContext, AFingerprint);
end;

function TTyTestHistory.ConsecutiveFailures(const ATestId, ABuildContext,
  AFingerprint: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  for Index := High(FEntries) downto 0 do
  begin
    if not Matches(Index, ATestId, ABuildContext, AFingerprint) then
      Continue;
    if (FEntries[Index].Result = 'failed') or
      (FEntries[Index].Result = 'error') then
      Inc(Result)
    else
      Exit;
  end;
end;

function TTyTestHistory.AverageDuration(const ATestId, ABuildContext,
  AFingerprint: string): Int64;
var
  Index, Total: Integer;
  Sum: Int64;
begin
  Sum := 0;
  Total := 0;
  for Index := 0 to High(FEntries) do
    if Matches(Index, ATestId, ABuildContext, AFingerprint) then
    begin
      Sum := Sum + FEntries[Index].DurationMs;
      Inc(Total);
    end;
  if Total = 0 then
    Exit(0);
  Result := Sum div Total;
end;

function TTyTestHistory.PassRatePercent(const ATestId, ABuildContext,
  AFingerprint: string): Integer;
var
  Total: Integer;
begin
  Total := CountFor(ATestId, ABuildContext, AFingerprint);
  if Total = 0 then
    Exit(0);
  Result := (PassesFor(ATestId, ABuildContext, AFingerprint) * 100) div
    Total;
end;

function TTyTestHistory.IsFlaky(const ATestId, ABuildContext,
  AFingerprint: string): Boolean;
begin
  Result := (CountFor(ATestId, ABuildContext, AFingerprint) >= 3) and
    (PassesFor(ATestId, ABuildContext, AFingerprint) > 0) and
    (FailsFor(ATestId, ABuildContext, AFingerprint) > 0);
end;

function TTyTestHistory.IsProvenStable(const ATestId, ABuildContext,
  AFingerprint: string): Boolean;
var
  Total: Integer;
begin
  Total := CountFor(ATestId, ABuildContext, AFingerprint);
  Result := (Total >= 3) and
    (PassesFor(ATestId, ABuildContext, AFingerprint) = Total);
end;

end.
