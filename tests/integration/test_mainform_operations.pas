unit test_mainform_operations;

{$mode objfpc}{$H+}

interface

uses
  tyControls.ListBox,
  Classes, SysUtils, Controls, StdCtrls, fpcunit, testregistry,
  tyfpcode.app.operations, tyfpcode.core.settings, tyfpcode.mainform,
  test_support;

type
  TTyControlAccess = class(TControl);

  TMainFormOperationsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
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

function TMainFormOperationsTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FindOwnedComponent(FForm, AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

procedure TMainFormOperationsTests.TheOverlayListsTheStartedBuild;
var
  List: TTyListBox;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  FForm.OpenOperations;
  List := ChildNamed('OperationsList') as TTyListBox;
  AssertEquals('the started build lists', 1, List.Items.Count);
  AssertTrue('the build row survives',
    Pos('Build project', List.Items.Text) > 0);
  AssertTrue('the overlay is visible',
    ChildNamed('OperationsHost').Visible);
end;

procedure TMainFormOperationsTests.InvokingStopRequestsCancelThroughTheButton;
var
  Found: TTyOperation;
  List: TTyListBox;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  FForm.OpenOperations;
  List := ChildNamed('OperationsList') as TTyListBox;
  AssertEquals('the started build lists', 1, List.Items.Count);
  List.ItemIndex := 0;
  FForm.InvokeOperationsForTest;
  AssertTrue('the started operation is found',
    FForm.Operations.TryFind(
      FForm.Operations.ListOperations[0].Id, Found));
  AssertTrue('invoking requests cancel through the stop path',
    Found.CancelRequested);
  AssertTrue('the overlay dismisses after invoke',
    not ChildNamed('OperationsHost').Visible);
end;

procedure TMainFormOperationsTests.DismissingKeepsTheOperationAlive;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  FForm.OpenOperations;
  FForm.CloseOperations;
  AssertFalse('the overlay dismisses',
    ChildNamed('OperationsHost').Visible);
  AssertEquals('the operation survives the dismiss', 1,
    FForm.Operations.ActiveCount);
end;

procedure TMainFormOperationsTests.HierarchyListsParentWithAggregatePlusIndentedChild;
var
  ChildRow: string;
  FirstChild: string;
  Index: Integer;
  List: TTyListBox;
  ParentId: string;
  ParentRow: string;
  SecondChild: string;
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
  List := ChildNamed('OperationsList') as TTyListBox;
  AssertEquals('parent plus two children list', 3, List.Items.Count);
  ParentRow := List.Items[0];
  AssertTrue('the parent shows the derived aggregate',
    Pos('62%%', ParentRow) > 0);
  AssertFalse('the parent is not indented',
    (Length(ParentRow) > 0) and (ParentRow[1] = ' '));
  ChildRow := '';
  for Index := 0 to List.Items.Count - 1 do
    if Pos('Compile packages', List.Items[Index]) > 0 then
      ChildRow := List.Items[Index];
  AssertTrue('the child row lists', ChildRow <> '');
  AssertTrue('the child row is indented',
    (Length(ChildRow) >= 2) and (Copy(ChildRow, 1, 2) = '  '));
  AssertTrue('the channel count lists',
    Pos('[1 events]', List.Items.Text) > 0);
end;

procedure TMainFormOperationsTests.InvokingChildRequestsCancelKeepsParentActive;
var
  ChildAt: Integer;
  ChildId: string;
  Found: TTyOperation;
  Index: Integer;
  List: TTyListBox;
  ParentId: string;
begin
  FForm.StartOperationForTest('build', 'Build project', 'demo.lpi');
  ParentId := FForm.Operations.ListOperations[0].Id;
  ChildId := FForm.Operations.StartChildOperation(ParentId, 'compile',
    'Compile packages', 'demo.lpi', 1);
  FForm.OpenOperations;
  List := ChildNamed('OperationsList') as TTyListBox;
  Index := -1;
  for ChildAt := 0 to List.Items.Count - 1 do
    if Pos('Compile packages', List.Items[ChildAt]) > 0 then
      Index := ChildAt;
  AssertTrue('the child row lists', Index >= 0);
  List.ItemIndex := Index;
  FForm.InvokeOperationsForTest;
  AssertTrue('the child is found', FForm.Operations.TryFind(ChildId, Found));
  AssertTrue('invoking requests cancel on the child',
    Found.CancelRequested);
  AssertTrue('the parent stays active',
    FForm.Operations.TryFind(ParentId, Found));
  AssertEquals(Ord(opsRunning), Ord(Found.State));
  AssertTrue('the overlay dismisses after invoke',
    not ChildNamed('OperationsHost').Visible);
end;

initialization
  RegisterTest(TMainFormOperationsTests);

end.
