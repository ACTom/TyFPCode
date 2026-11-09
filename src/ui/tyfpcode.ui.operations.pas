unit tyfpcode.ui.operations;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.operations, tyfpcode.app.quickpick;

function OperationRowText(const AOperation: TTyOperation): string;
function OperationDisplayText(const AOperation: TTyOperation; ADepth,
  AAggregateProgress, AChannelCount: Integer): string;
function OperationPickItems(ACenter: TTyOperationCenter): TTyPickItems;

implementation

const
  OperationStateIcons: array[TTyOperationState] of string = ('clock',
    'loader', 'circle-check', 'circle-x', 'ban');

function OperationStateText(const AState: TTyOperationState): string;
begin
  case AState of
    opsQueued: Result := 'Queued';
    opsRunning: Result := 'Running';
    opsSucceeded: Result := 'Succeeded';
    opsFailed: Result := 'Failed';
    opsCancelled: Result := 'Cancelled';
  end;
end;

function OperationRowText(const AOperation: TTyOperation): string;
begin
  Result := OperationDisplayText(AOperation, 0, AOperation.Progress, 0);
end;

function OperationDisplayText(const AOperation: TTyOperation; ADepth,
  AAggregateProgress, AChannelCount: Integer): string;
var
  Depth: Integer;
begin
  Depth := ADepth;
  if Depth < 0 then
    Depth := 0;
  Result := StringOfChar(' ', Depth * 2) +
    OperationStateText(AOperation.State) + ' ' + AOperation.Kind +
    ': ' + AOperation.Title + ' (' + AOperation.Id + ') ' +
    IntToStr(AAggregateProgress) + '%%';
  if AOperation.CancelRequested then
    Result := Result + ' cancel requested';
  if AOperation.Outcome <> '' then
    Result := Result + ' - ' + AOperation.Outcome;
  if AChannelCount > 0 then
    Result := Result + ' [' + IntToStr(AChannelCount) + ' events]';
end;

function OperationDepth(ACenter: TTyOperationCenter;
  const AId: string): Integer;
var
  Current: TTyOperation;
  NextId: string;
  Steps: Integer;
begin
  Result := 0;
  NextId := AId;
  Steps := 0;
  while Steps < 64 do
  begin
    if not ACenter.TryFind(NextId, Current) then
      Exit;
    if Current.ParentId = '' then
      Exit;
    Inc(Result);
    NextId := Current.ParentId;
    Inc(Steps);
  end;
end;

function OperationPickItems(ACenter: TTyOperationCenter): TTyPickItems;
var
  Index: Integer;
  Listed: TTyOperations;
begin
  Listed := ACenter.ListOperations;
  Result := nil;
  SetLength(Result, Length(Listed));
  for Index := 0 to High(Listed) do
  begin
    Result[Index] := Default(TTyPickItem);
    Result[Index].Id := Listed[Index].Id;
    Result[Index].Title := OperationDisplayText(Listed[Index],
      OperationDepth(ACenter, Listed[Index].Id),
      ACenter.AggregateProgress(Listed[Index].Id),
      Length(ACenter.ListChannelEvents(Listed[Index].Id)));
    Result[Index].Detail := Listed[Index].Context;
    Result[Index].Icon := OperationStateIcons[Listed[Index].State];
    Result[Index].Enabled := True;
    Result[Index].Tag := Index;
  end;
end;

end.
