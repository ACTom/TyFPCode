unit tyfpcode.term.history;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.term.task;

const
  HistoryMaxEntries = 128;

type
  TTyTaskOutcome = (ttoCompleted, ttoFailed, ttoCancelled, ttoRefused);

  TTyTaskHistoryEntry = record
    TaskName: string;
    PlanNames: TTyTaskNameArray;
    ExitCode: Integer;
    Outcome: TTyTaskOutcome;
    StartedAt: TDateTime;
    FinishedAt: TDateTime;
  end;

  TTyTaskHistory = class
  private
    FEntries: array of TTyTaskHistoryEntry;
    function GetCount: Integer;
    function GetEntry(AIndex: Integer): TTyTaskHistoryEntry;
  public
    procedure RecordRun(const ATaskName: string;
      const APlanNames: array of string; AExitCode: Integer;
      AOutcome: TTyTaskOutcome; AStarted, AFinished: TDateTime);
    function LastResultFor(const AName: string;
      out AEntry: TTyTaskHistoryEntry): Boolean;
    property Count: Integer read GetCount;
    property Entries[AIndex: Integer]: TTyTaskHistoryEntry read GetEntry;
      default;
  end;

implementation

function TTyTaskHistory.GetCount: Integer;
begin
  Result := Length(FEntries);
end;

function TTyTaskHistory.GetEntry(AIndex: Integer): TTyTaskHistoryEntry;
begin
  Result := FEntries[AIndex];
end;

procedure TTyTaskHistory.RecordRun(const ATaskName: string;
  const APlanNames: array of string; AExitCode: Integer;
  AOutcome: TTyTaskOutcome; AStarted, AFinished: TDateTime);
var
  Entry: TTyTaskHistoryEntry;
  Index: Integer;
begin
  Entry.TaskName := ATaskName;
  SetLength(Entry.PlanNames, Length(APlanNames));
  for Index := 0 to High(APlanNames) do
    Entry.PlanNames[Index] := APlanNames[Index];
  Entry.ExitCode := AExitCode;
  Entry.Outcome := AOutcome;
  Entry.StartedAt := AStarted;
  Entry.FinishedAt := AFinished;
  SetLength(FEntries, Length(FEntries) + 1);
  FEntries[High(FEntries)] := Entry;
  while Length(FEntries) > HistoryMaxEntries do
  begin
    for Index := 0 to High(FEntries) - 1 do
      FEntries[Index] := FEntries[Index + 1];
    SetLength(FEntries, Length(FEntries) - 1);
  end;
end;

function TTyTaskHistory.LastResultFor(const AName: string;
  out AEntry: TTyTaskHistoryEntry): Boolean;
var
  Index: Integer;
begin
  for Index := High(FEntries) downto 0 do
    if SameText(FEntries[Index].TaskName, AName) then
    begin
      AEntry := FEntries[Index];
      Exit(True);
    end;
  AEntry := Default(TTyTaskHistoryEntry);
  Result := False;
end;

end.
