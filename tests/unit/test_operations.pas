unit test_operations;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.operations;

type
  TOperationCenterTests = class(TTestCase)
  private
    FCenter: TTyOperationCenter;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure StartAssignsStableId;
    procedure ProgressUpdates;
    procedure CancelRequestsWithoutDeleting;
    procedure FinishRetiresToRecentWithOutcome;
    procedure ActiveListsBeforeRecent;
    procedure HistoryCapsAtBound;
    procedure ChildStartKeepsStableIdPlusParentLink;
    procedure AggregateDerivesWeightedMean;
    procedure AggregateWithNoChildrenKeepsStoredProgress;
    procedure FinishingChildKeepsParentActive;
    procedure UnknownParentRefusesByName;
    procedure ConflictingToolchainClaimRefusesByName;
    procedure UnrelatedClaimStaysStartable;
    procedure FinishReleasesTheClaim;
    procedure ChannelAppendRetainsSourcePlusText;
    procedure ChannelCapKeepsNewestWithDroppedCounts;
  end;

implementation

procedure TOperationCenterTests.SetUp;
begin
  inherited SetUp;
  FCenter := TTyOperationCenter.Create;
end;

procedure TOperationCenterTests.TearDown;
begin
  FCenter.Free;
  FCenter := nil;
  inherited TearDown;
end;

procedure TOperationCenterTests.StartAssignsStableId;
var
  Found: TTyOperation;
  StartedId: string;
begin
  StartedId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  AssertTrue('the started operation is found',
    FCenter.TryFind(StartedId, Found));
  AssertEquals('build', Found.Kind);
  AssertEquals('Build project', Found.Title);
  AssertEquals('demo.lpi', Found.Context);
  AssertEquals(Ord(opsRunning), Ord(Found.State));
end;

procedure TOperationCenterTests.ProgressUpdates;
var
  Found: TTyOperation;
  StartedId: string;
begin
  StartedId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  FCenter.UpdateProgress(StartedId, 40);
  AssertTrue('the progressed operation is found',
    FCenter.TryFind(StartedId, Found));
  AssertEquals('progress reaches the row', 40, Found.Progress);
end;

procedure TOperationCenterTests.CancelRequestsWithoutDeleting;
var
  Found: TTyOperation;
  StartedId: string;
begin
  StartedId := FCenter.StartOperation('run', 'Run program', 'demo');
  FCenter.RequestCancel(StartedId);
  AssertTrue('a cancel request keeps the row',
    FCenter.TryFind(StartedId, Found));
  AssertTrue('the row names the request', Found.CancelRequested);
  AssertEquals(Ord(opsRunning), Ord(Found.State));
end;

procedure TOperationCenterTests.FinishRetiresToRecentWithOutcome;
var
  Listed: TTyOperations;
  StartedId: string;
begin
  StartedId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  FCenter.FinishOperation(StartedId, opsSucceeded, 'ok');
  AssertEquals('no active operation remains', 0, FCenter.ActiveCount);
  AssertEquals('one recent operation remains', 1, FCenter.RecentCount);
  Listed := FCenter.ListOperations;
  AssertEquals('the list carries the one row', 1, Length(Listed));
  AssertEquals(Ord(opsSucceeded), Ord(Listed[0].State));
  AssertEquals('ok', Listed[0].Outcome);
end;

procedure TOperationCenterTests.ActiveListsBeforeRecent;
var
  Listed: TTyOperations;
  FirstId: string;
  SecondId: string;
begin
  FirstId := FCenter.StartOperation('build', 'First build', 'demo.lpi');
  FCenter.FinishOperation(FirstId, opsSucceeded, 'ok');
  SecondId := FCenter.StartOperation('run', 'Second run', 'demo');
  Listed := FCenter.ListOperations;
  AssertEquals('both rows list', 2, Length(Listed));
  AssertEquals('the active row lists first', SecondId, Listed[0].Id);
  AssertEquals('the recent row lists last', FirstId, Listed[1].Id);
end;

procedure TOperationCenterTests.HistoryCapsAtBound;
var
  Index: Integer;
  Listed: TTyOperations;
begin
  for Index := 1 to OperationHistoryLimit + 5 do
    FCenter.FinishOperation(
      FCenter.StartOperation('build', 'Build ' + IntToStr(Index), 'demo.lpi'),
      opsSucceeded, 'ok');
  Listed := FCenter.ListOperations;
  AssertEquals('recent history caps at the bound',
    OperationHistoryLimit, Length(Listed));
end;

procedure TOperationCenterTests.ChildStartKeepsStableIdPlusParentLink;
var
  Found: TTyOperation;
  ParentId: string;
  ChildId: string;
begin
  ParentId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  ChildId := FCenter.StartChildOperation(ParentId, 'compile',
    'Compile packages', 'demo.lpi', 3);
  AssertTrue('the child operation is found',
    FCenter.TryFind(ChildId, Found));
  AssertEquals('the child keeps the parent link', ParentId, Found.ParentId);
  AssertEquals('the child keeps the weight', 3, Found.Weight);
  AssertTrue('stable ids differ', ParentId <> ChildId);
end;

procedure TOperationCenterTests.AggregateDerivesWeightedMean;
var
  ParentId: string;
  FirstChild: string;
  SecondChild: string;
begin
  ParentId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  FirstChild := FCenter.StartChildOperation(ParentId, 'compile',
    'Compile packages', 'demo.lpi', 3);
  SecondChild := FCenter.StartChildOperation(ParentId, 'link',
    'Link', 'demo.lpi', 1);
  FCenter.UpdateProgress(FirstChild, 80);
  FCenter.UpdateProgress(SecondChild, 10);
  AssertEquals('parent aggregates weighted children', 62,
    FCenter.AggregateProgress(ParentId));
end;

procedure TOperationCenterTests.AggregateWithNoChildrenKeepsStoredProgress;
var
  StartedId: string;
begin
  StartedId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  FCenter.UpdateProgress(StartedId, 40);
  AssertEquals('childless aggregate keeps stored progress', 40,
    FCenter.AggregateProgress(StartedId));
end;

procedure TOperationCenterTests.FinishingChildKeepsParentActive;
var
  Found: TTyOperation;
  ParentId: string;
  ChildId: string;
begin
  ParentId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  ChildId := FCenter.StartChildOperation(ParentId, 'compile',
    'Compile packages', 'demo.lpi', 1);
  FCenter.FinishOperation(ChildId, opsSucceeded, 'ok');
  AssertTrue('the parent stays active', FCenter.TryFind(ParentId, Found));
  AssertEquals(Ord(opsRunning), Ord(Found.State));
  AssertEquals('one active operation remains', 1, FCenter.ActiveCount);
end;

procedure TOperationCenterTests.UnknownParentRefusesByName;
var
  RefusedId: string;
begin
  RefusedId := FCenter.StartChildOperation('op-999', 'compile',
    'Compile packages', 'demo.lpi', 1);
  AssertEquals('unknown parent refuses with empty id', '', RefusedId);
end;

procedure TOperationCenterTests.ConflictingToolchainClaimRefusesByName;
var
  OwnerId: string;
  RefusedId: string;
begin
  OwnerId := FCenter.StartOperationWithResources('build', 'Build project',
    'demo.lpi', ['toolchain:default']);
  AssertTrue('the owning operation starts', OwnerId <> '');
  AssertFalse('the conflicting claim refuses',
    FCenter.CanStartResources(['toolchain:default']));
  RefusedId := FCenter.StartOperationWithResources('build', 'Second build',
    'demo.lpi', ['toolchain:default']);
  AssertEquals('conflict refuses with empty id', '', RefusedId);
  AssertEquals('the owner names the operation', OwnerId,
    FCenter.ResourceOwner('toolchain:default'));
end;

procedure TOperationCenterTests.UnrelatedClaimStaysStartable;
begin
  FCenter.StartOperationWithResources('build', 'Build project',
    'demo.lpi', ['toolchain:default']);
  AssertTrue('unrelated claims stay startable',
    FCenter.CanStartResources(['toolchain:other']));
end;

procedure TOperationCenterTests.FinishReleasesTheClaim;
var
  StartedId: string;
begin
  StartedId := FCenter.StartOperationWithResources('build', 'Build project',
    'demo.lpi', ['toolchain:default']);
  FCenter.FinishOperation(StartedId, opsSucceeded, 'ok');
  AssertTrue('finish releases the claim',
    FCenter.CanStartResources(['toolchain:default']));
  AssertEquals('released resource names nobody', '',
    FCenter.ResourceOwner('toolchain:default'));
end;

procedure TOperationCenterTests.ChannelAppendRetainsSourcePlusText;
var
  Listed: TTyChannelEvents;
  StartedId: string;
begin
  StartedId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  FCenter.AppendChannelEvent(StartedId, 'fpc', 'compiling demo.pas');
  Listed := FCenter.ListChannelEvents(StartedId);
  AssertEquals('one event is retained', 1, Length(Listed));
  AssertEquals('fpc', Listed[0].Source);
  AssertEquals('compiling demo.pas', Listed[0].Text);
  AssertEquals('the event names the operation', StartedId,
    Listed[0].OperationId);
end;

procedure TOperationCenterTests.ChannelCapKeepsNewestWithDroppedCounts;
var
  Index: Integer;
  Listed: TTyChannelEvents;
  StartedId: string;
begin
  StartedId := FCenter.StartOperation('build', 'Build project', 'demo.lpi');
  for Index := 1 to OperationChannelLimit + 5 do
    FCenter.AppendChannelEvent(StartedId, 'fpc',
      'event ' + IntToStr(Index));
  Listed := FCenter.ListChannelEvents(StartedId);
  AssertEquals('channels cap at the bound', OperationChannelLimit,
    Length(Listed));
  AssertEquals('dropped counts are kept', 5,
    FCenter.DroppedChannelCount(StartedId));
  AssertEquals('newest events are kept', 'event 6', Listed[0].Text);
  AssertEquals('the last event is kept',
    'event ' + IntToStr(OperationChannelLimit + 5),
    Listed[High(Listed)].Text);
end;

initialization
  RegisterTest(TOperationCenterTests);

end.
