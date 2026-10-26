unit tyfpcode.app.operations;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  OperationHistoryLimit = 20;
  OperationChannelLimit = 200;

type
  TTyOperationState = (opsQueued, opsRunning, opsSucceeded, opsFailed,
    opsCancelled);

  TTyOperation = record
    Id: string;
    Kind: string;
    Title: string;
    Context: string;
    State: TTyOperationState;
    Progress: Integer;
    CancelRequested: Boolean;
    Outcome: string;
    ParentId: string;
    Weight: Integer;
    StartedTick: QWord;
    FinishedTick: QWord;
  end;

  TTyOperations = array of TTyOperation;

  TTyChannelEvent = record
    OperationId: string;
    Source: string;
    Text: string;
    Sequence: Integer;
  end;

  TTyChannelEvents = array of TTyChannelEvent;

  TTyResourceClaim = record
    Resource: string;
    OperationId: string;
  end;

  TTyResourceClaims = array of TTyResourceClaim;

  TTyChannelDropped = record
    OperationId: string;
    Dropped: Integer;
  end;

  TTyChannelDrops = array of TTyChannelDropped;

  TTyOperationCenter = class
  private
    FItems: TTyOperations;
    FNext: Integer;
    FClaims: TTyResourceClaims;
    FChannelEvents: TTyChannelEvents;
    FChannelSequence: Integer;
    FChannelDropped: TTyChannelDrops;
    function IndexOf(const AId: string): Integer;
    function IsActive(const AState: TTyOperationState): Boolean;
    function DroppedIndexOf(const AId: string): Integer;
    procedure ReleaseClaims(const AId: string);
  public
    constructor Create;
    function StartOperation(const AKind, ATitle, AContext: string): string;
    function StartOperationWithResources(const AKind, ATitle,
      AContext: string; const AResources: array of string): string;
    function CanStartResources(const AResources: array of string): Boolean;
    function ResourceOwner(const AResource: string): string;
    function StartChildOperation(const AParentId, AKind, ATitle,
      AContext: string; AWeight: Integer): string;
    function AggregateProgress(const AId: string): Integer;
    procedure AppendChannelEvent(const AOperationId, ASource,
      AText: string);
    function ListChannelEvents(const AOperationId: string): TTyChannelEvents;
    function DroppedChannelCount(const AOperationId: string): Integer;
    function TryFind(const AId: string; out AOperation: TTyOperation): Boolean;
    procedure UpdateProgress(const AId: string; AProgress: Integer);
    procedure RequestCancel(const AId: string);
    procedure FinishOperation(const AId: string; AState: TTyOperationState;
      const AOutcome: string);
    function ActiveCount: Integer;
    function RecentCount: Integer;
    function ListOperations: TTyOperations;
  end;

function OperationElapsedMs(const AOperation: TTyOperation): QWord;
function OperationIsActive(const AOperation: TTyOperation): Boolean;

implementation

function OperationIsActive(const AOperation: TTyOperation): Boolean;
begin
  Result := (AOperation.State = opsQueued) or
    (AOperation.State = opsRunning);
end;

function OperationElapsedMs(const AOperation: TTyOperation): QWord;
begin
  if AOperation.FinishedTick >= AOperation.StartedTick then
    Result := AOperation.FinishedTick - AOperation.StartedTick
  else
    Result := GetTickCount64 - AOperation.StartedTick;
end;

constructor TTyOperationCenter.Create;
begin
  inherited Create;
  FNext := 0;
end;

function TTyOperationCenter.IndexOf(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FItems) do
    if FItems[I].Id = AId then
      Exit(I);
  Result := -1;
end;

function TTyOperationCenter.IsActive(const AState: TTyOperationState): Boolean;
begin
  Result := (AState = opsQueued) or (AState = opsRunning);
end;

function TTyOperationCenter.DroppedIndexOf(const AId: string): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FChannelDropped) do
    if FChannelDropped[I].OperationId = AId then
      Exit(I);
  Result := -1;
end;

procedure TTyOperationCenter.ReleaseClaims(const AId: string);
var
  I: Integer;
  Kept: Integer;
begin
  Kept := 0;
  for I := 0 to High(FClaims) do
    if FClaims[I].OperationId <> AId then
    begin
      FClaims[Kept] := FClaims[I];
      Inc(Kept);
    end;
  SetLength(FClaims, Kept);
end;

function TTyOperationCenter.StartOperation(const AKind, ATitle,
  AContext: string): string;
var
  Current: TTyOperation;
begin
  Inc(FNext);
  Current.Id := 'op-' + IntToStr(FNext);
  Current.Kind := AKind;
  Current.Title := ATitle;
  Current.Context := AContext;
  Current.State := opsRunning;
  Current.Progress := 0;
  Current.CancelRequested := False;
  Current.Outcome := '';
  Current.ParentId := '';
  Current.Weight := 1;
  Current.StartedTick := GetTickCount64;
  Current.FinishedTick := 0;
  SetLength(FItems, Length(FItems) + 1);
  FItems[High(FItems)] := Current;
  Result := Current.Id;
end;

function TTyOperationCenter.ResourceOwner(const AResource: string): string;
var
  I: Integer;
begin
  if AResource = '' then
    Exit('');
  for I := 0 to High(FClaims) do
    if FClaims[I].Resource = AResource then
      Exit(FClaims[I].OperationId);
  Result := '';
end;

function TTyOperationCenter.CanStartResources(
  const AResources: array of string): Boolean;
var
  I: Integer;
begin
  for I := 0 to High(AResources) do
    if ResourceOwner(AResources[I]) <> '' then
      Exit(False);
  Result := True;
end;

function TTyOperationCenter.StartOperationWithResources(const AKind, ATitle,
  AContext: string; const AResources: array of string): string;
var
  Claim: TTyResourceClaim;
  I: Integer;
  StartedId: string;
begin
  if CanStartResources(AResources) = False then
    Exit('');
  StartedId := StartOperation(AKind, ATitle, AContext);
  for I := 0 to High(AResources) do
  begin
    if AResources[I] = '' then
      Continue;
    if ResourceOwner(AResources[I]) = StartedId then
      Continue;
    Claim.Resource := AResources[I];
    Claim.OperationId := StartedId;
    SetLength(FClaims, Length(FClaims) + 1);
    FClaims[High(FClaims)] := Claim;
  end;
  Result := StartedId;
end;

function TTyOperationCenter.StartChildOperation(const AParentId, AKind,
  ATitle, AContext: string; AWeight: Integer): string;
var
  Current: TTyOperation;
begin
  if IndexOf(AParentId) < 0 then
    Exit('');
  if AWeight <= 0 then
    AWeight := 1;
  Inc(FNext);
  Current.Id := 'op-' + IntToStr(FNext);
  Current.Kind := AKind;
  Current.Title := ATitle;
  Current.Context := AContext;
  Current.State := opsRunning;
  Current.Progress := 0;
  Current.CancelRequested := False;
  Current.Outcome := '';
  Current.ParentId := AParentId;
  Current.Weight := AWeight;
  Current.StartedTick := GetTickCount64;
  Current.FinishedTick := 0;
  SetLength(FItems, Length(FItems) + 1);
  FItems[High(FItems)] := Current;
  Result := Current.Id;
end;

function TTyOperationCenter.AggregateProgress(const AId: string): Integer;
var
  At: Integer;
  I: Integer;
  ChildWeight: Integer;
  WeightSum: Integer;
  ValueSum: Integer;
  HasChild: Boolean;
begin
  At := IndexOf(AId);
  if At < 0 then
    Exit(0);
  WeightSum := 0;
  ValueSum := 0;
  HasChild := False;
  for I := 0 to High(FItems) do
    if FItems[I].ParentId = AId then
    begin
      HasChild := True;
      ChildWeight := FItems[I].Weight;
      if ChildWeight <= 0 then
        ChildWeight := 1;
      Inc(WeightSum, ChildWeight);
      Inc(ValueSum, FItems[I].Progress * ChildWeight);
    end;
  if HasChild = False then
    Exit(FItems[At].Progress);
  if WeightSum <= 0 then
    Exit(FItems[At].Progress);
  Result := ValueSum div WeightSum;
end;

procedure TTyOperationCenter.AppendChannelEvent(const AOperationId, ASource,
  AText: string);
var
  DroppedAt: Integer;
  Event: TTyChannelEvent;
  Found: Integer;
  I: Integer;
  Kept: Integer;
begin
  if IndexOf(AOperationId) < 0 then
    Exit;
  Inc(FChannelSequence);
  Event.OperationId := AOperationId;
  Event.Source := ASource;
  Event.Text := AText;
  Event.Sequence := FChannelSequence;
  SetLength(FChannelEvents, Length(FChannelEvents) + 1);
  FChannelEvents[High(FChannelEvents)] := Event;
  Kept := 0;
  for I := 0 to High(FChannelEvents) do
    if FChannelEvents[I].OperationId = AOperationId then
      Inc(Kept);
  while Kept > OperationChannelLimit do
  begin
    Found := -1;
    for I := 0 to High(FChannelEvents) do
      if FChannelEvents[I].OperationId = AOperationId then
      begin
        Found := I;
        Break;
      end;
    if Found < 0 then
      Break;
    for I := Found to High(FChannelEvents) - 1 do
      FChannelEvents[I] := FChannelEvents[I + 1];
    SetLength(FChannelEvents, Length(FChannelEvents) - 1);
    DroppedAt := DroppedIndexOf(AOperationId);
    if DroppedAt < 0 then
    begin
      SetLength(FChannelDropped, Length(FChannelDropped) + 1);
      DroppedAt := High(FChannelDropped);
      FChannelDropped[DroppedAt].OperationId := AOperationId;
      FChannelDropped[DroppedAt].Dropped := 0;
    end;
    Inc(FChannelDropped[DroppedAt].Dropped);
    Dec(Kept);
  end;
end;

function TTyOperationCenter.ListChannelEvents(
  const AOperationId: string): TTyChannelEvents;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to High(FChannelEvents) do
    if FChannelEvents[I].OperationId = AOperationId then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := FChannelEvents[I];
    end;
end;

function TTyOperationCenter.DroppedChannelCount(
  const AOperationId: string): Integer;
var
  At: Integer;
begin
  At := DroppedIndexOf(AOperationId);
  if At < 0 then
    Exit(0);
  Result := FChannelDropped[At].Dropped;
end;

function TTyOperationCenter.TryFind(const AId: string;
  out AOperation: TTyOperation): Boolean;
var
  At: Integer;
begin
  At := IndexOf(AId);
  Result := At >= 0;
  if Result then
    AOperation := FItems[At]
  else
    AOperation := Default(TTyOperation);
end;

procedure TTyOperationCenter.UpdateProgress(const AId: string;
  AProgress: Integer);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At < 0 then
    Exit;
  if AProgress < 0 then
    AProgress := 0;
  if AProgress > 100 then
    AProgress := 100;
  FItems[At].Progress := AProgress;
end;

procedure TTyOperationCenter.RequestCancel(const AId: string);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At < 0 then
    Exit;
  FItems[At].CancelRequested := True;
end;

procedure TTyOperationCenter.FinishOperation(const AId: string;
  AState: TTyOperationState; const AOutcome: string);
var
  At: Integer;
begin
  At := IndexOf(AId);
  if At < 0 then
    Exit;
  if IsActive(FItems[At].State) = False then
    Exit;
  if IsActive(AState) then
    Exit;
  FItems[At].State := AState;
  FItems[At].Outcome := AOutcome;
  FItems[At].FinishedTick := GetTickCount64;
  ReleaseClaims(AId);
end;

function TTyOperationCenter.ActiveCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FItems) do
    if IsActive(FItems[I].State) then
      Inc(Result);
end;

function TTyOperationCenter.RecentCount: Integer;
var
  Listed: TTyOperations;
begin
  Listed := ListOperations;
  Result := Length(Listed) - ActiveCount;
end;

function TTyOperationCenter.ListOperations: TTyOperations;
var
  I: Integer;
  Kept: Integer;
begin
  Result := nil;
  for I := 0 to High(FItems) do
    if IsActive(FItems[I].State) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := FItems[I];
    end;
  Kept := 0;
  for I := High(FItems) downto 0 do
  begin
    if IsActive(FItems[I].State) then
      Continue;
    if Kept >= OperationHistoryLimit then
      Break;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := FItems[I];
    Inc(Kept);
  end;
end;

end.
