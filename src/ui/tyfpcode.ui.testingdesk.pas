unit tyfpcode.ui.testingdesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.app.commandcenter, tyfpcode.app.controller,
  tyfpcode.app.testing, tyfpcode.ui.bookmarksframe,
  tyfpcode.ui.editordesk, tyfpcode.ui.testingframe;

type
  TTyTestingDesk = class(TComponent)
  private
    FController: TAppController;
    FFocused: TTyFocusedEditor;
    FFrame: TTyTestingFrame;
    FGraphKey: string;
    FOnGo: TTyPlaceEvent;
    FOnShow: TNotifyEvent;
    FSaves: Integer;
    FSeen: Integer;
    FTesting: TTyTesting;
    function GraphKey: string;
    function HasFailed: Boolean;
    function HasTests: Boolean;
    function TestAtCaret(out AProject, ATest: string): Boolean;
    procedure HandleDebug(Sender: TObject);
    procedure HandleGo(Sender: TObject);
    procedure HandleMenu(Sender: TObject);
    procedure HandleRunAll(Sender: TObject);
    procedure HandleRunChosen(Sender: TObject);
    procedure HandleRunFailed(Sender: TObject);
    procedure HandleStop(Sender: TObject);
    procedure ShowButtons;
  public
    constructor Create(AOwner: TComponent; AFocused: TTyFocusedEditor;
      AFrame: TTyTestingFrame); reintroduce;
    destructor Destroy; override;
    procedure Bind(AController: TAppController);
    procedure Poll;
    procedure RunCommand(const AId: string);
    procedure AskCommand(const AId: string; var AState: TTyCommandState);
    property Testing: TTyTesting read FTesting;
    property OnGo: TTyPlaceEvent read FOnGo write FOnGo;
    property OnShow: TNotifyEvent read FOnShow write FOnShow;
  end;

const
  TestingDeskCommands: array[0..5] of string = ('workbench.test.all',
    'workbench.test.failed', 'workbench.test.selected',
    'workbench.test.debug', 'workbench.test.atcursor',
    'workbench.test.stop');

resourcestring
  TestingDeskNoTests = 'No open project has tests that can be run here.';
  TestingDeskNoFailed = 'No test failed.';
  TestingDeskNotChosen = 'Select a test in Testing first.';
  TestingDeskNotOnTest = 'The cursor is not in a test.';
  TestingDeskIdle = 'No tests are running.';
  TestingDeskRunning = 'Tests are running.';

implementation

uses
  ATSynEdit, tyfpcode.test.session, tyfpcode.test.sources;

constructor TTyTestingDesk.Create(AOwner: TComponent;
  AFocused: TTyFocusedEditor; AFrame: TTyTestingFrame);
begin
  inherited Create(AOwner);
  FFocused := AFocused;
  FFrame := AFrame;
  FSeen := -1;
  FFrame.RunAllButton.OnClick := @HandleRunAll;
  FFrame.RunChosenButton.OnClick := @HandleRunChosen;
  FFrame.RunFailedButton.OnClick := @HandleRunFailed;
  FFrame.DebugButton.OnClick := @HandleDebug;
  FFrame.StopButton.OnClick := @HandleStop;
  FFrame.RunItem.OnClick := @HandleRunChosen;
  FFrame.DebugItem.OnClick := @HandleDebug;
  FFrame.GoToItem.OnClick := @HandleGo;
  FFrame.TestMenu.OnPopup := @HandleMenu;
  FFrame.TestsTree.OnDblClick := @HandleGo;
end;

destructor TTyTestingDesk.Destroy;
begin
  FTesting.Free;
  inherited Destroy;
end;

procedure TTyTestingDesk.Bind(AController: TAppController);
begin
  FController := AController;
  FreeAndNil(FTesting);
  if not Assigned(AController) then
    Exit;
  FTesting := TTyTesting.Create(AController);
  FFrame.Bind(FTesting);
end;

function TTyTestingDesk.GraphKey: string;
var
  Index: Integer;
begin
  Result := IntToStr(FController.ProjectRevision);
  for Index := 0 to FController.Graph.ProjectCount - 1 do
    Result := Result + '|' + FController.Graph.Projects[Index].Path;
end;

procedure TTyTestingDesk.Poll;
begin
  if not Assigned(FTesting) then
    Exit;
  if GraphKey <> FGraphKey then
  begin
    FGraphKey := GraphKey;
    FTesting.Refresh;
  end
  else if FController.SaveCount <> FSaves then
    FTesting.RescanSources;
  FSaves := FController.SaveCount;
  FTesting.Poll;
  if FTesting.Revision = FSeen then
    Exit;
  FSeen := FTesting.Revision;
  FFrame.Render;
  ShowButtons;
end;

function TTyTestingDesk.HasTests: Boolean;
var
  Index: Integer;
begin
  for Index := 0 to FTesting.Count - 1 do
    if FTesting[Index].Kind = trkConsole then
      Exit(True);
  Result := False;
end;

function TTyTestingDesk.HasFailed: Boolean;
begin
  Result := FTesting.CountOf(tesFailed) + FTesting.CountOf(tesError) > 0;
end;

procedure TTyTestingDesk.ShowButtons;
var
  Chosen, IsIdle: Boolean;
  Node: TTyTestNode;
begin
  IsIdle := FTesting.State = tisIdle;
  Chosen := FFrame.TryChosen(Node);
  FFrame.RunAllButton.Enabled := IsIdle and HasTests;
  FFrame.RunChosenButton.Enabled := IsIdle and Chosen;
  FFrame.RunFailedButton.Enabled := IsIdle and HasFailed;
  FFrame.DebugButton.Enabled := IsIdle and Chosen and Node.IsTest;
  FFrame.StopButton.Enabled := not IsIdle;
end;

procedure TTyTestingDesk.HandleMenu(Sender: TObject);
var
  Node: TTyTestNode;
  Place: TTyTestPlace;
begin
  ShowButtons;
  FFrame.RunItem.Enabled := FFrame.RunChosenButton.Enabled;
  FFrame.DebugItem.Enabled := FFrame.DebugButton.Enabled;
  FFrame.GoToItem.Enabled := FFrame.TryChosen(Node) and
    FTesting[Node.Project].TryPlace(
    FTesting[Node.Project].Session.Rows[Node.First].Suite,
    FTesting[Node.Project].Session.Rows[Node.First].Name, Place);
end;

procedure TTyTestingDesk.HandleRunAll(Sender: TObject);
begin
  FTesting.RunAll;
end;

procedure TTyTestingDesk.HandleRunFailed(Sender: TObject);
begin
  FTesting.RunFailed;
end;

procedure TTyTestingDesk.HandleRunChosen(Sender: TObject);
var
  Node: TTyTestNode;
begin
  if FFrame.TryChosen(Node) then
    FTesting.RunTests(FTesting[Node.Project].Path,
      FFrame.ChosenTests(Node));
end;

procedure TTyTestingDesk.HandleDebug(Sender: TObject);
var
  Node: TTyTestNode;
begin
  if FFrame.TryChosen(Node) and Node.IsTest then
    FTesting.DebugTest(FTesting[Node.Project].Path, TestName(
      FTesting[Node.Project].Session.Rows[Node.First]));
end;

procedure TTyTestingDesk.HandleStop(Sender: TObject);
begin
  FTesting.Stop;
end;

procedure TTyTestingDesk.HandleGo(Sender: TObject);
var
  Node: TTyTestNode;
  Place: TTyTestPlace;
begin
  if FFrame.TryChosen(Node) and
    ((Sender <> FFrame.TestsTree) or Node.IsTest) and
    FTesting[Node.Project].TryPlace(
    FTesting[Node.Project].Session.Rows[Node.First].Suite,
    FTesting[Node.Project].Session.Rows[Node.First].Name, Place) and
    Assigned(FOnGo) then
    FOnGo(Place.Path, Place.Line);
end;

function TTyTestingDesk.TestAtCaret(out AProject, ATest: string): Boolean;
var
  Editor: TATSynEdit;
begin
  AProject := '';
  ATest := '';
  Editor := FFocused();
  Result := Assigned(Editor) and (Editor.Carets.Count > 0) and
    Assigned(FController.Document) and FTesting.TestAt(
    FController.Document.Path, Editor.Carets[0].PosY + 1, AProject, ATest);
end;

procedure TTyTestingDesk.RunCommand(const AId: string);
var
  Path, Test: string;
begin
  if (AId <> 'workbench.test.stop') and Assigned(FOnShow) then
    FOnShow(Self);
  case AId of
    'workbench.test.all': HandleRunAll(Self);
    'workbench.test.failed': HandleRunFailed(Self);
    'workbench.test.selected': HandleRunChosen(Self);
    'workbench.test.debug':
      if TestAtCaret(Path, Test) then
      begin
        FFrame.ChooseTest(Test);
        FTesting.DebugTest(Path, Test);
      end
      else
        HandleDebug(Self);
    'workbench.test.atcursor':
      if TestAtCaret(Path, Test) then
      begin
        FFrame.ChooseTest(Test);
        FTesting.RunTests(Path, [Test]);
      end;
    'workbench.test.stop': HandleStop(Self);
  end;
end;

procedure TTyTestingDesk.AskCommand(const AId: string;
  var AState: TTyCommandState);
var
  Node: TTyTestNode;
  Path, Test: string;

  procedure Need(AHas: Boolean; const AReason: string);
  begin
    if AHas or not AState.Enabled then
      Exit;
    AState.Enabled := False;
    AState.Reason := AReason;
  end;

begin
  if AId = 'workbench.test.stop' then
  begin
    Need(FTesting.State <> tisIdle, TestingDeskIdle);
    Exit;
  end;
  Need(HasTests, TestingDeskNoTests);
  Need(FTesting.State = tisIdle, TestingDeskRunning);
  case AId of
    'workbench.test.failed':
      Need(HasFailed, TestingDeskNoFailed);
    'workbench.test.selected':
      Need(FFrame.TryChosen(Node), TestingDeskNotChosen);
    'workbench.test.debug':
      Need(TestAtCaret(Path, Test) or (FFrame.TryChosen(Node) and
        Node.IsTest), TestingDeskNotChosen);
    'workbench.test.atcursor':
      Need(TestAtCaret(Path, Test), TestingDeskNotOnTest);
  end;
end;

end.
