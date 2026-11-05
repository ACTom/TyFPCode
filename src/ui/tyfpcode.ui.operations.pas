unit tyfpcode.ui.operations;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.operations;

type
  ITyOperationSurface = interface
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

  TTyOperationView = class
  private
    FSurface: ITyOperationSurface;
    function DepthOf(const ACenter: TTyOperationCenter;
      const AId: string): Integer;
  public
    constructor Create(const ASurface: ITyOperationSurface);
    destructor Destroy; override;
    procedure Render(const ACenter: TTyOperationCenter);
  end;

function OperationRowText(const AOperation: TTyOperation): string;
function OperationDisplayText(const AOperation: TTyOperation; ADepth,
  AAggregateProgress, AChannelCount: Integer): string;

implementation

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

constructor TTyOperationView.Create(const ASurface: ITyOperationSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyOperationView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

function TTyOperationView.DepthOf(const ACenter: TTyOperationCenter;
  const AId: string): Integer;
var
  Current: TTyOperation;
  Found: Boolean;
  NextId: string;
  Steps: Integer;
begin
  Result := 0;
  NextId := AId;
  Steps := 0;
  while Steps < 64 do
  begin
    Found := ACenter.TryFind(NextId, Current);
    if Found = False then
      Exit;
    if Current.ParentId = '' then
      Exit;
    Inc(Result);
    NextId := Current.ParentId;
    Inc(Steps);
  end;
end;

procedure TTyOperationView.Render(const ACenter: TTyOperationCenter);
var
  Aggregate: Integer;
  ChannelCount: Integer;
  I: Integer;
  Listed: TTyOperations;
begin
  Listed := ACenter.ListOperations;
  FSurface.ClearChoices;
  for I := 0 to High(Listed) do
  begin
    Aggregate := ACenter.AggregateProgress(Listed[I].Id);
    ChannelCount := Length(ACenter.ListChannelEvents(Listed[I].Id));
    FSurface.AppendChoice(OperationDisplayText(Listed[I],
      DepthOf(ACenter, Listed[I].Id), Aggregate, ChannelCount));
  end;
end;

end.
