unit tyfpcode.ui.testingframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, Menus, tyControls.Frame,
  tyControls.Panel, tyControls.TyLabel, tyControls.ToolBar,
  tyControls.GlyphButtons, tyControls.ProgressBar, tyControls.TreeView,
  tyControls.Splitter, tyControls.RichEdit, tyControls.Empty,
  tyControls.Menu, tyfpcode.app.testing, tyfpcode.core.treesurface,
  tyfpcode.test.session, tyfpcode.ui.treesurface;

type
  TTyTestNode = record
    Project: Integer;
    First: Integer;
    Last: Integer;
    IsTest: Boolean;
    Title: string;
  end;

  TTyTestingFrame = class(TTyFrame)
    TestToolBar: TTyToolBar;
    RunAllButton: TTySpeedButton;
    RunChosenButton: TTySpeedButton;
    RunFailedButton: TTySpeedButton;
    DebugButton: TTySpeedButton;
    StopButton: TTySpeedButton;
    SummaryPanel: TTyPanel;
    SummaryLabel: TTyLabel;
    Progress: TTyProgressBar;
    DetailPanel: TTyPanel;
    DetailLabel: TTyLabel;
    DetailEdit: TTyRichEdit;
    DetailSplitter: TTySplitter;
    TestsTree: TTyTreeView;
    NoTests: TTyEmpty;
    TestMenu: TTyPopupMenu;
    RunItem: TMenuItem;
    DebugItem: TMenuItem;
    GoToItem: TMenuItem;
  private
    FKey: string;
    FNodes: array of TTyTestNode;
    FOpened: TStringList;
    FShownTest: string;
    FSurface: TTyVirtualTreeSurface;
    FSurfaceRef: ITyTreeSurface;
    FTesting: TTyTesting;
    function AddTestNode(AParent: TTyTreeNodeId; AProject, AFirst,
      ALast: Integer; AIsTest: Boolean; const ATitle: string;
      AExpanded: Boolean): TTyTreeNodeId;
    function StateOfNode(const ANode: TTyTestNode): TTyTestState;
    function StructureKey: string;
    function SummaryText: string;
    procedure HandleExpand(ANode: TTyTreeNodeId; AExpanded: Boolean);
    procedure HandleSelect(Sender: TObject);
    procedure Rebuild;
    procedure ShowDetail;
    procedure ShowProgress;
    procedure ShowStates;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Bind(ATesting: TTyTesting);
    procedure Render;
    function TryChosen(out ANode: TTyTestNode): Boolean;
    function ChosenTests(const ANode: TTyTestNode): TStringArray;
    procedure ChooseTest(const ATest: string);
    function FirstControl: TWinControl;
    property Surface: TTyVirtualTreeSurface read FSurface;
  end;

resourcestring
  TestingNoProjects = 'No tests here. A project has tests when its program ' +
    'uses consoletestrunner and its units register descendants of ' +
    'TTestCase.';
  TestingWindowRunner = 'This project shows its tests in a window of its ' +
    'own (guitestrunner). Use consoletestrunner in its program to run them ' +
    'here.';
  TestingLooking = 'Looking for tests';
  TestingBuilding = 'Building the test program';
  TestingListing = 'Asking the program for its tests';
  TestingCountFormat = '%d tests';
  TestingRunningFormat = '%d of %d';
  TestingPassedFormat = '%d passed';
  TestingFailedFormat = '%d failed';
  TestingIgnoredFormat = '%d left out';
  TestingNotRunFormat = '%d not run';
  TestingNodeFormat = '%s  (%d)';
  TestingTimeFormat = '%s  %d ms';

implementation

uses
  ComCtrls, tyControls.Icons.Lucide, tyfpcode.test.sources,
  tyfpcode.ui.theme;

{$R *.lfm}

const
  StateIcons: array[TTyTestState] of string = ('circle-dashed', 'clock',
    'loader', 'circle-check', 'circle-x', 'circle-alert', 'circle-minus',
    'circle-dashed');
  WorstFirst: array[0..7] of TTyTestState = (tesError, tesFailed,
    tesRunning, tesWaiting, tesNotRun, tesUnknown, tesIgnored, tesPassed);

constructor TTyTestingFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  RunAllButton.IconFont := TyLucideFont;
  RunChosenButton.IconFont := TyLucideFont;
  RunFailedButton.IconFont := TyLucideFont;
  DebugButton.IconFont := TyLucideFont;
  StopButton.IconFont := TyLucideFont;
  DetailEdit.PlainText := True;
  FSurface := TTyVirtualTreeSurface.Create(TestsTree);
  FSurfaceRef := FSurface;
  FSurface.OnNodeExpandChanged := @HandleExpand;
  FOpened := TStringList.Create;
  FOpened.Sorted := True;
  FOpened.Duplicates := dupIgnore;
  TestsTree.OnSelectionChanged := @HandleSelect;
end;

destructor TTyTestingFrame.Destroy;
begin
  if Assigned(FSurface) then
    FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  FOpened.Free;
  inherited Destroy;
end;

procedure TTyTestingFrame.HandleExpand(ANode: TTyTreeNodeId;
  AExpanded: Boolean);
var
  Known: Integer;
begin
  if (ANode < 0) or (ANode > High(FNodes)) then
    Exit;
  if AExpanded then
    FOpened.Add(FNodes[ANode].Title)
  else if FOpened.Find(FNodes[ANode].Title, Known) then
    FOpened.Delete(Known);
end;

procedure TTyTestingFrame.Bind(ATesting: TTyTesting);
begin
  FTesting := ATesting;
  FKey := '?';
  Render;
end;

function TTyTestingFrame.StructureKey: string;
var
  Index: Integer;
begin
  Result := '';
  for Index := 0 to FTesting.Count - 1 do
    Result := Result + Format('%s %d %d|', [FTesting[Index].Path,
      Ord(FTesting[Index].Kind), FTesting[Index].Session.Listing]);
end;

function TTyTestingFrame.AddTestNode(AParent: TTyTreeNodeId; AProject,
  AFirst, ALast: Integer; AIsTest: Boolean; const ATitle: string;
  AExpanded: Boolean): TTyTreeNodeId;
begin
  Result := FSurface.AddNode(AParent, ATitle, '', AExpanded);
  SetLength(FNodes, Result + 1);
  FNodes[Result].Project := AProject;
  FNodes[Result].First := AFirst;
  FNodes[Result].Last := ALast;
  FNodes[Result].IsTest := AIsTest;
  FNodes[Result].Title := ATitle;
end;

procedure TTyTestingFrame.Rebuild;
var
  First, Index, Last, Row: Integer;
  Rows: TTyTestRows;
  Root, Suite: TTyTreeNodeId;
  Title: string;
begin
  FNodes := nil;
  FShownTest := '?';
  FSurface.BeginUpdate;
  try
    FSurface.Clear;
    for Index := 0 to FTesting.Count - 1 do
    begin
      Rows := FTesting[Index].Session.Rows;
      if Rows = nil then
        Continue;
      Root := AddTestNode(TyNoTreeNode, Index, 0, High(Rows), False,
        ChangeFileExt(ExtractFileName(FTesting[Index].Path), ''), True);
      First := 0;
      while First <= High(Rows) do
      begin
        Last := First;
        while (Last < High(Rows)) and
          (Rows[Last + 1].Suite = Rows[First].Suite) do
          Inc(Last);
        Title := Rows[First].Suite;
        Suite := AddTestNode(Root, Index, First, Last, False, Title,
          FOpened.IndexOf(Title) >= 0);
        for Row := First to Last do
          AddTestNode(Suite, Index, Row, Row, True, Rows[Row].Name, False);
        First := Last + 1;
      end;
    end;
  finally
    FSurface.EndUpdate;
  end;
end;

function TTyTestingFrame.StateOfNode(const ANode: TTyTestNode): TTyTestState;
var
  Row: Integer;
  Seen: set of TTyTestState;
begin
  Seen := [];
  for Row := ANode.First to ANode.Last do
    Include(Seen, FTesting[ANode.Project].Session.Rows[Row].State);
  for Result in WorstFirst do
    if Result in Seen then
      Exit;
  Result := tesUnknown;
end;

procedure TTyTestingFrame.ShowStates;
var
  Id: Integer;
  Ink: TColor;
  State: TTyTestState;
  Title: string;
begin
  for Id := 0 to High(FNodes) do
  begin
    State := StateOfNode(FNodes[Id]);
    Ink := clDefault;
    if State in [tesFailed, tesError] then
      Ink := ThemeTokenColor('--danger');
    Title := FNodes[Id].Title;
    if not FNodes[Id].IsTest then
      Title := Format(TestingNodeFormat, [Title, FNodes[Id].Last -
        FNodes[Id].First + 1]);
    FSurface.ChangeNode(Id, Title, StateIcons[State], Ink);
  end;
  TestsTree.Invalidate;
end;

function TTyTestingFrame.SummaryText: string;

  procedure Add(const AFormat: string; ACount: Integer);
  begin
    if ACount = 0 then
      Exit;
    if Result <> '' then
      Result := Result + ', ';
    Result := Result + Format(AFormat, [ACount]);
  end;

var
  Index, Tests: Integer;
begin
  Result := '';
  case FTesting.State of
    tisBuilding: Exit(TestingBuilding);
    tisListing: Exit(TestingListing);
    tisRunning:
      if FTesting.Planned > 0 then
        Result := Format(TestingRunningFormat, [FTesting.Done,
          FTesting.Planned]);
  end;
  Add(TestingPassedFormat, FTesting.CountOf(tesPassed));
  Add(TestingFailedFormat, FTesting.CountOf(tesFailed) +
    FTesting.CountOf(tesError));
  Add(TestingIgnoredFormat, FTesting.CountOf(tesIgnored));
  Add(TestingNotRunFormat, FTesting.CountOf(tesNotRun));
  if Result <> '' then
    Exit;
  Tests := 0;
  for Index := 0 to FTesting.Count - 1 do
    Inc(Tests, Length(FTesting[Index].Session.Rows));
  Result := Format(TestingCountFormat, [Tests]);
end;

procedure TTyTestingFrame.ShowProgress;
var
  Failed: Boolean;
begin
  Failed := FTesting.CountOf(tesFailed) + FTesting.CountOf(tesError) > 0;
  SummaryLabel.Caption := SummaryText;
  if (FTesting.State in [tisBuilding, tisListing]) or
    ((FTesting.State = tisRunning) and (FTesting.Planned = 0)) then
    Progress.Style := pbstMarquee
  else
    Progress.Style := pbstNormal;
  Progress.Visible := FTesting.State <> tisIdle;
  if Failed then
    Progress.State := pbsError
  else
    Progress.State := pbsNormal;
  if FTesting.Planned > 0 then
  begin
    Progress.Max := FTesting.Planned;
    Progress.Position := FTesting.Done;
  end;
end;

procedure TTyTestingFrame.ShowDetail;
var
  Node: TTyTestNode;
  Row: TTyTestRow;
  Told, Title: string;
begin
  Title := '';
  Told := FTesting.Reason;
  if TryChosen(Node) and Node.IsTest then
  begin
    Row := FTesting[Node.Project].Session.Rows[Node.First];
    Title := Row.Name;
    if Row.Milliseconds > 0 then
      Title := Format(TestingTimeFormat, [Title, Row.Milliseconds]);
    if Row.Message <> '' then
    begin
      Told := Row.Message;
      if (Row.ExceptionClass <> '') and
        (Row.ExceptionClass <> 'EAssertionFailedError') then
        Told := Row.ExceptionClass + ': ' + Told;
    end
    else if not (Row.State in [tesUnknown, tesNotRun]) then
      Told := '';
  end;
  if FShownTest = Title + '|' + Told then
    Exit;
  FShownTest := Title + '|' + Told;
  DetailLabel.Caption := Title;
  DetailEdit.Text := Told;
end;

procedure TTyTestingFrame.Render;
var
  HasRows: Boolean;
  Index: Integer;
begin
  if not Assigned(FTesting) then
    Exit;
  if StructureKey <> FKey then
  begin
    FKey := StructureKey;
    Rebuild;
  end;
  ShowStates;
  ShowProgress;
  ShowDetail;
  HasRows := FNodes <> nil;
  NoTests.Visible := not HasRows;
  TestsTree.Visible := HasRows;
  NoTests.Description := TestingNoProjects;
  if FTesting.HasWindowRunner then
    NoTests.Description := TestingWindowRunner;
  for Index := 0 to FTesting.Count - 1 do
    if FTesting[Index].Kind = trkConsole then
      NoTests.Description := TestingLooking;
end;

function TTyTestingFrame.TryChosen(out ANode: TTyTestNode): Boolean;
var
  Id: TTyTreeNodeId;
begin
  Id := FSurface.SelectedNode;
  Result := (Id >= 0) and (Id <= High(FNodes));
  ANode := Default(TTyTestNode);
  if Result then
    ANode := FNodes[Id];
end;

function TTyTestingFrame.ChosenTests(
  const ANode: TTyTestNode): TStringArray;
var
  Index: Integer;
  Rows: TTyTestRows;
begin
  Result := nil;
  Rows := FTesting[ANode.Project].Session.Rows;
  if ANode.Last - ANode.First >= High(Rows) then
    Exit;
  SetLength(Result, ANode.Last - ANode.First + 1);
  for Index := 0 to High(Result) do
    Result[Index] := TestName(Rows[ANode.First + Index]);
end;

procedure TTyTestingFrame.ChooseTest(const ATest: string);
var
  Id: Integer;
  Parent_: PTyTreeNode;
begin
  for Id := 0 to High(FNodes) do
    if FNodes[Id].IsTest and (TestName(FTesting[FNodes[Id].Project].
      Session.Rows[FNodes[Id].First]) = ATest) then
    begin
      Parent_ := TestsTree.GetParent(FSurface.TreeNodeOf(Id));
      while Assigned(Parent_) do
      begin
        TestsTree.Expanded[Parent_] := True;
        Parent_ := TestsTree.GetParent(Parent_);
      end;
      FSurface.SelectNode(Id);
      TestsTree.ScrollIntoView(FSurface.TreeNodeOf(Id));
      ShowDetail;
      Exit;
    end;
end;

function TTyTestingFrame.FirstControl: TWinControl;
begin
  Result := TestsTree;
  if NoTests.Visible then
    Result := DetailEdit;
end;

procedure TTyTestingFrame.HandleSelect(Sender: TObject);
begin
  if Assigned(FTesting) then
    ShowDetail;
end;

end.
