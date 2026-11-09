unit test_mainform_operations;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.app.operations, tyfpcode.core.settings, tyfpcode.mainform,
  test_support;

type
  TMainFormOperationsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function RowsText: string;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheOverlayListsTheStartedBuild;
    procedure InvokingStopRequestsCancelThroughTheButton;
    procedure DismissingKeepsTheOperationAlive;
    procedure HierarchyListsParentWithAggregatePlusIndentedChild;
    procedure InvokingChildRequestsCancelKeepsParentActive;
  end;

implementation

procedure TMainFormOperationsTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormOperationsTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormOperationsTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FRoot := CreateTestDirectory('tyfpcode-operations-');
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormOperationsTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
  StateDirectory: string;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  RestoreUserSettings;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the operations temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormOperationsTests.RowsText: string;
var
  Index: Integer;
  Titles: TStringArray;
begin
  Titles := FForm.QuickPickTitlesForTest;
  Result := '';
  for Index := 0 to High(Titles) do
    Result := Result + Titles[Index] + LineEnding;
end;

procedure TMainFormOperationsTests.TheOverlayListsTheStartedBuild;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  FForm.OpenOperations;
  AssertEquals('the started build lists', 1,
    Length(FForm.QuickPickTitlesForTest));
  AssertTrue('the build row survives', Pos('Build project', RowsText) > 0);
  AssertEquals('its context is the detail', 'demo.lpi',
    FForm.QuickPickDetailsForTest[0]);
  AssertTrue('the overlay is visible', FForm.QuickPickShowing);
end;

procedure TMainFormOperationsTests.InvokingStopRequestsCancelThroughTheButton;
var
  Found: TTyOperation;
  OperationId: string;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  FForm.OpenOperations;
  AssertEquals('the started build lists', 1,
    Length(FForm.QuickPickTitlesForTest));
  OperationId := FForm.Operations.ListOperations[0].Id;
  FForm.InvokeQuickPickItemForTest(OperationId);
  AssertTrue('the started operation is found',
    FForm.Operations.TryFind(OperationId, Found));
  AssertTrue('invoking requests cancel through the stop path',
    Found.CancelRequested);
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

procedure TMainFormOperationsTests.DismissingKeepsTheOperationAlive;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  FForm.OpenOperations;
  FForm.CloseQuickPick;
  AssertFalse('the overlay dismisses', FForm.QuickPickShowing);
  AssertEquals('the operation survives the dismiss', 1,
    FForm.Operations.ActiveCount);
end;

procedure TMainFormOperationsTests.HierarchyListsParentWithAggregatePlusIndentedChild;
var
  ChildRow: string;
  FirstChild: string;
  Index: Integer;
  ParentId: string;
  ParentRow: string;
  SecondChild: string;
  Titles: TStringArray;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  ParentId := FForm.Operations.ListOperations[0].Id;
  FirstChild := FForm.Operations.StartChildOperation(ParentId, 'compile',
    'Compile packages', 'demo.lpi', 3);
  SecondChild := FForm.Operations.StartChildOperation(ParentId, 'link',
    'Link', 'demo.lpi', 1);
  FForm.Operations.UpdateProgress(FirstChild, 80);
  FForm.Operations.UpdateProgress(SecondChild, 10);
  FForm.Operations.AppendChannelEvent(SecondChild, 'fpc', 'linking');
  FForm.OpenOperations;
  Titles := FForm.QuickPickTitlesForTest;
  AssertEquals('parent plus two children list', 3, Length(Titles));
  ParentRow := Titles[0];
  AssertTrue('the parent shows the derived aggregate',
    Pos('62%%', ParentRow) > 0);
  AssertFalse('the parent is not indented',
    (Length(ParentRow) > 0) and (ParentRow[1] = ' '));
  ChildRow := '';
  for Index := 0 to High(Titles) do
    if Pos('Compile packages', Titles[Index]) > 0 then
      ChildRow := Titles[Index];
  AssertTrue('the child row lists', ChildRow <> '');
  AssertTrue('the child row is indented',
    (Length(ChildRow) >= 2) and (Copy(ChildRow, 1, 2) = '  '));
  AssertTrue('the channel count lists', Pos('[1 events]', RowsText) > 0);
end;

procedure TMainFormOperationsTests.InvokingChildRequestsCancelKeepsParentActive;
var
  ChildId: string;
  Found: TTyOperation;
  ParentId: string;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  ParentId := FForm.Operations.ListOperations[0].Id;
  ChildId := FForm.Operations.StartChildOperation(ParentId, 'compile',
    'Compile packages', 'demo.lpi', 1);
  FForm.OpenOperations;
  AssertTrue('the child row lists', Pos('Compile packages', RowsText) > 0);
  FForm.InvokeQuickPickItemForTest(ChildId);
  AssertTrue('the child is found', FForm.Operations.TryFind(ChildId, Found));
  AssertTrue('invoking requests cancel on the child',
    Found.CancelRequested);
  AssertTrue('the parent stays active',
    FForm.Operations.TryFind(ParentId, Found));
  AssertEquals(Ord(opsRunning), Ord(Found.State));
  AssertFalse('the overlay dismisses after invoke', FForm.QuickPickShowing);
end;

initialization
  RegisterTest(TMainFormOperationsTests);

end.
