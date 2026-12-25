unit tyfpcode.ui.vcsdesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, tyfpcode.app.commandcenter,
  tyfpcode.app.editortabs, tyfpcode.app.quickpick,
  tyfpcode.app.repository, tyfpcode.core.process,
  tyfpcode.ui.blameframe, tyfpcode.ui.differenceframe,
  tyfpcode.ui.historyframe, tyfpcode.ui.sourcecontrolframe,
  tyfpcode.ui.tabbody, tyfpcode.vcs.gitlog, tyfpcode.vcs.snapshot;

type
  TTyOpenPageEvent = procedure(const AId, ATitle: string;
    APreview: Boolean) of object;
  TTyHasPageEvent = function(const AId: string): Boolean of object;
  TTyCurrentPlace = function(out APath: string;
    out ALine: Integer): Boolean of object;
  TTyMayMove = function(const ARoot: string): Boolean of object;
  TTyActionBegun = procedure(const ATitle: string) of object;
  TTyActionEnded = procedure(const ATitle: string; ASucceeded: Boolean;
    const AText: string) of object;

  TTyVcsDesk = class(TComponent)
  private
    FBlame: TTyBlameFrame;
    FBlameLine: Integer;
    FBranchSeen: QWord;
    FCommit: string;
    FDesk: TTyRepositoryDesk;
    FDifference: TTyDifferenceFrame;
    FFrame: TTySourceControlFrame;
    FHistory: TTyHistoryFrame;
    FOnBegun: TTyActionBegun;
    FOnChanged: TNotifyEvent;
    FOnEnded: TTyActionEnded;
    FOnHasPage: TTyHasPageEvent;
    FOnMayMove: TTyMayMove;
    FOnOpenFile: TTyOpenLineEvent;
    FOnOpenPage: TTyOpenPageEvent;
    FOnPlace: TTyCurrentPlace;
    FPages: TStringList;
    FShown: string;
    FSnapshot: TTyRepositorySnapshot;
    FBarText: string;
    function BranchText: string;
    function CurrentPath(out ALine: Integer): string;
    function HasRemoteWork(AAction: TTyRepositoryAction): Boolean;
    function PathState(const APath: string; out AState: TTyPathState): Boolean;
    procedure ChooseFrame(AFrame: TControl);
    procedure DropClosedPages;
    procedure ForgetPages;
    procedure HandleBlamedCommit(const APath, ACommit: string);
    procedure HandleDone(AAction: TTyRepositoryAction; ASucceeded: Boolean;
      const AText: string);
    procedure HandleMenuBlame(Sender: TObject);
    procedure HandleMenuChanges(Sender: TObject);
    procedure HandleMenuFile(Sender: TObject);
    procedure HandleMenuHistory(Sender: TObject);
    procedure HandleOpenCommitFile(const ACommit: TTyCommit;
      const AFile: TTyCommitFile);
    procedure HandleOpenLine(const APath: string; ALine: Integer);
    procedure HandleStage(ADifference: TTyDifference; AChange: Integer);
    procedure HandleWantFiles(AHistory: TTyHistory; const ACommit: string);
    procedure HandleMore(AHistory: TTyHistory);
    procedure NoteBegun(ABegun: Boolean; AAction: TTyRepositoryAction);
    procedure OpenPage(const AId, ATitle: string; APreview: Boolean);
    procedure RefreshBar;
  public
    constructor Create(AOwner: TComponent; AParent: TWinControl;
      const AProcesses: ITyProcessFactory;
      const AGitExecutable: string); reintroduce;
    destructor Destroy; override;
    procedure Bind(AFrame: TTySourceControlFrame);
    procedure SetCodeFont(const AName: string; ASize: Integer);
    procedure LeaveRepository;
    procedure Follow(ASnapshot: TTyRepositorySnapshot; const AKey: string);
    procedure Poll;
    procedure ShowPage(const AId: string);
    procedure HidePage;
    procedure RunCommand(const AId: string);
    procedure AskCommand(const AId: string; var AState: TTyCommandState);
    procedure OpenChange(const APath: string; AStaged: Boolean);
    procedure OpenHistory(const APath: string);
    procedure OpenBlame(const APath: string; ALine: Integer);
    procedure PrepareBranches;
    procedure ChooseBranch(const AItem: TTyPickItem);
    function BranchItems(const AQuery: string): TTyPickItems;
    function HasBranchNews: Boolean;
    property Desk: TTyRepositoryDesk read FDesk;
    property DifferenceFrame: TTyDifferenceFrame read FDifference;
    property HistoryFrame: TTyHistoryFrame read FHistory;
    property BlameFrame: TTyBlameFrame read FBlame;
    property OnBegun: TTyActionBegun read FOnBegun write FOnBegun;
    property OnChanged: TNotifyEvent read FOnChanged write FOnChanged;
    property OnEnded: TTyActionEnded read FOnEnded write FOnEnded;
    property OnHasPage: TTyHasPageEvent read FOnHasPage write FOnHasPage;
    property OnMayMove: TTyMayMove read FOnMayMove write FOnMayMove;
    property OnOpenFile: TTyOpenLineEvent read FOnOpenFile
      write FOnOpenFile;
    property OnOpenPage: TTyOpenPageEvent read FOnOpenPage
      write FOnOpenPage;
    property OnPlace: TTyCurrentPlace read FOnPlace write FOnPlace;
  end;

  TTyVcsBody = class(TInterfacedObject, ITyTabBody)
  private
    FDesk: TTyVcsDesk;
    FOnShown: TNotifyEvent;
  public
    constructor Create(ADesk: TTyVcsDesk; AOnShown: TNotifyEvent);
    procedure ShowTab(const ATab: TTyEditorTab);
    procedure HideBody;
  end;

const
  VcsDeskCommands: array[0..10] of string = ('workbench.git.changes',
    'workbench.git.nextchange', 'workbench.git.previouschange',
    'workbench.git.stagechange', 'workbench.git.fetch',
    'workbench.git.pull', 'workbench.git.push', 'workbench.git.cancel',
    'workbench.git.history', 'workbench.git.filehistory',
    'workbench.git.blame');

resourcestring
  VcsNeedsRepository = 'The folder is not in a Git repository.';
  VcsNeedsFile = 'Open a file of the repository first.';
  VcsNeedsDifference = 'Open the difference of a file first.';
  VcsNoMoreChanges = 'There is no other change.';
  VcsNothingToStage = 'This difference is not between the last commit, ' +
    'the index and the working tree.';
  VcsBusy = 'A Git command is running.';
  VcsNotBusy = 'No Git command is running.';
  VcsDetached = '%s (no branch)';
  VcsAhead = '%s  %d to push';
  VcsBehind = '%s  %d to pull';
  VcsActionFetch = 'Fetch';
  VcsActionPull = 'Pull';
  VcsActionPush = 'Push';
  VcsActionSwitch = 'Switch Branch';
  VcsActionCreate = 'Create Branch';
  VcsActionStage = 'Stage Change';
  VcsActionUnstage = 'Unstage Change';

implementation

constructor TTyVcsBody.Create(ADesk: TTyVcsDesk; AOnShown: TNotifyEvent);
begin
  inherited Create;
  FDesk := ADesk;
  FOnShown := AOnShown;
end;

procedure TTyVcsBody.ShowTab(const ATab: TTyEditorTab);
begin
  FDesk.ShowPage(ATab.Id);
  if Assigned(FOnShown) then
    FOnShown(FDesk);
end;

procedure TTyVcsBody.HideBody;
begin
  FDesk.HidePage;
end;

constructor TTyVcsDesk.Create(AOwner: TComponent; AParent: TWinControl;
  const AProcesses: ITyProcessFactory; const AGitExecutable: string);

  procedure Place(AFrame: TWinControl; const AName: string);
  begin
    AFrame.Name := AName;
    AFrame.Visible := False;
    AFrame.Parent := AParent;
    AFrame.Align := alClient;
  end;

begin
  inherited Create(AOwner);
  FPages := TStringList.Create;
  FDesk := TTyRepositoryDesk.Create(AProcesses, AGitExecutable);
  FDesk.OnDone := @HandleDone;
  FDifference := TTyDifferenceFrame.Create(AOwner);
  Place(FDifference, 'DifferenceFrame');
  FDifference.OnOpen := @HandleOpenLine;
  FDifference.OnStage := @HandleStage;
  FHistory := TTyHistoryFrame.Create(AOwner);
  Place(FHistory, 'HistoryFrame');
  FHistory.OnMore := @HandleMore;
  FHistory.OnWantFiles := @HandleWantFiles;
  FHistory.OnOpenFile := @HandleOpenCommitFile;
  FBlame := TTyBlameFrame.Create(AOwner);
  Place(FBlame, 'BlameFrame');
  FBlame.OnCommit := @HandleBlamedCommit;
  FBlame.OnOpen := @HandleOpenLine;
end;

destructor TTyVcsDesk.Destroy;
begin
  FDesk.Free;
  FPages.Free;
  inherited Destroy;
end;

procedure TTyVcsDesk.Bind(AFrame: TTySourceControlFrame);
begin
  FFrame := AFrame;
  FFrame.OnCommand := @RunCommand;
  FFrame.OpenChangesItem.OnClick := @HandleMenuChanges;
  FFrame.OpenFileItem.OnClick := @HandleMenuFile;
  FFrame.FileHistoryItem.OnClick := @HandleMenuHistory;
  FFrame.BlameItem.OnClick := @HandleMenuBlame;
end;

procedure TTyVcsDesk.SetCodeFont(const AName: string; ASize: Integer);
begin
  FDifference.SetCodeFont(AName, ASize);
  FBlame.SetCodeFont(AName, ASize);
end;

function TTyVcsDesk.BranchText: string;
begin
  Result := '';
  if not Assigned(FSnapshot) then
    Exit;
  Result := string(FSnapshot.Branch);
  if FSnapshot.Detached then
    Exit(Format(VcsDetached, [Copy(string(FSnapshot.HeadOid), 1, 8)]));
  if FSnapshot.Ahead > 0 then
    Result := Format(VcsAhead, [Result, FSnapshot.Ahead]);
  if FSnapshot.Behind > 0 then
    Result := Format(VcsBehind, [Result, FSnapshot.Behind]);
end;

procedure TTyVcsDesk.RefreshBar;
var
  Busy: Boolean;
  Text: string;
begin
  if not Assigned(FFrame) then
    Exit;
  Busy := FDesk.Action <> rpaNone;
  Text := BranchText + '|' + BoolToStr(Busy, True) + '|' +
    BoolToStr(Assigned(FSnapshot), True);
  if Text = FBarText then
    Exit;
  FBarText := Text;
  FFrame.ShowBranch(BranchText, Assigned(FSnapshot), Busy);
end;

procedure TTyVcsDesk.Follow(ASnapshot: TTyRepositorySnapshot;
  const AKey: string);
begin
  FSnapshot := ASnapshot;
  if Assigned(ASnapshot) then
  begin
    if (FDesk.Root <> '') and not SameText(FDesk.Root, ASnapshot.Root) then
      ForgetPages;
    FDesk.Root := ASnapshot.Root;
    FDesk.Follow(AKey);
  end;
  RefreshBar;
end;

procedure TTyVcsDesk.LeaveRepository;
begin
  FSnapshot := nil;
  ForgetPages;
  FDesk.Root := '';
  RefreshBar;
end;

procedure TTyVcsDesk.ForgetPages;
begin
  FDifference.Bind(nil);
  FHistory.Bind(nil);
  FBlame.Bind(nil);
  FPages.Clear;
end;

procedure TTyVcsDesk.DropClosedPages;
var
  Index: Integer;
begin
  if not Assigned(FOnHasPage) then
    Exit;
  for Index := FPages.Count - 1 downto 0 do
    if not FOnHasPage(FPages[Index]) then
    begin
      if Assigned(FDifference.Difference) and
        (FDesk.PageOf(FPages[Index]) = FDifference.Difference) then
        FDifference.Bind(nil);
      if Assigned(FHistory.History) and
        (FDesk.PageOf(FPages[Index]) = FHistory.History) then
        FHistory.Bind(nil);
      if Assigned(FBlame.Blamed) and
        (FDesk.PageOf(FPages[Index]) = FBlame.Blamed) then
        FBlame.Bind(nil);
      FDesk.ClosePage(FPages[Index]);
      FPages.Delete(Index);
    end;
end;

procedure TTyVcsDesk.Poll;
begin
  DropClosedPages;
  FDesk.Poll;
  if FDifference.Visible then
    FDifference.Poll;
  if FBlame.Visible then
  begin
    FBlame.Poll;
    if (FBlameLine > 0) and Assigned(FBlame.Blamed) and
      FBlame.Blamed.Ready then
    begin
      FBlame.GoToLine(FBlameLine);
      FBlameLine := 0;
    end;
  end;
  if FHistory.Visible then
  begin
    FHistory.Poll;
    if (FCommit <> '') and Assigned(FHistory.History) and
      (Length(FHistory.History.Commits) > 0) then
    begin
      FHistory.Choose(FCommit);
      FCommit := '';
    end;
  end;
  RefreshBar;
end;

procedure TTyVcsDesk.ChooseFrame(AFrame: TControl);

  procedure Hide(AOther: TControl);
  begin
    if AOther <> AFrame then
      AOther.Visible := False;
  end;

begin
  Hide(FDifference);
  Hide(FHistory);
  Hide(FBlame);
  if Assigned(AFrame) and not AFrame.Visible then
  begin
    AFrame.Visible := True;
    AFrame.BringToFront;
  end;
end;

procedure TTyVcsDesk.ShowPage(const AId: string);
var
  Page: TObject;
begin
  FShown := AId;
  Page := FDesk.PageOf(AId);
  if Page is TTyDifference then
  begin
    FDifference.Bind(TTyDifference(Page));
    ChooseFrame(FDifference);
    FDifference.Poll;
  end
  else if Page is TTyHistory then
  begin
    FHistory.Bind(TTyHistory(Page));
    ChooseFrame(FHistory);
    FHistory.Poll;
  end
  else if Page is TTyBlamed then
  begin
    FBlame.Bind(TTyBlamed(Page));
    ChooseFrame(FBlame);
    FBlame.Poll;
  end
  else
    ChooseFrame(nil);
end;

procedure TTyVcsDesk.HidePage;
begin
  FShown := '';
  ChooseFrame(nil);
end;

procedure TTyVcsDesk.OpenPage(const AId, ATitle: string;
  APreview: Boolean);
begin
  if FPages.IndexOf(AId) < 0 then
    FPages.Add(AId);
  if Assigned(FOnOpenPage) then
    FOnOpenPage(AId, ATitle, APreview);
end;

function TTyVcsDesk.PathState(const APath: string;
  out AState: TTyPathState): Boolean;
begin
  AState := Default(TTyPathState);
  Result := False;
  if Assigned(FSnapshot) then
    for AState in FSnapshot.Paths do
      if string(AState.Path) = APath then
        Exit(True);
  AState := Default(TTyPathState);
end;

procedure TTyVcsDesk.OpenChange(const APath: string; AStaged: Boolean);
var
  Page: TTyDifference;
  State: TTyPathState;
begin
  PathState(APath, State);
  if AStaged then
    Page := FDesk.OpenDifference(DifferenceSpec(APath, RevisionHead,
      RevisionIndex, string(State.OriginalPath)))
  else
    Page := FDesk.OpenDifference(DifferenceSpec(APath, RevisionIndex,
      RevisionWorkingTree));
  OpenPage(Page.Id, Page.Title, True);
end;

procedure TTyVcsDesk.OpenHistory(const APath: string);
var
  Page: TTyHistory;
begin
  Page := FDesk.OpenHistory(APath);
  OpenPage(Page.Id, Page.Title, False);
end;

procedure TTyVcsDesk.OpenBlame(const APath: string; ALine: Integer);
var
  Page: TTyBlamed;
begin
  Page := FDesk.OpenBlame(APath);
  FBlameLine := ALine;
  OpenPage(Page.Id, Page.Title, False);
end;

procedure TTyVcsDesk.HandleBlamedCommit(const APath, ACommit: string);
begin
  FCommit := ACommit;
  OpenHistory(APath);
end;

procedure TTyVcsDesk.HandleOpenCommitFile(const ACommit: TTyCommit;
  const AFile: TTyCommitFile);
var
  Left: string;
  Page: TTyDifference;
begin
  Left := RevisionNothing;
  if ACommit.Parents <> '' then
    Left := Copy(ACommit.Parents + ' ', 1, Pos(' ', ACommit.Parents + ' ')
      - 1);
  Page := FDesk.OpenDifference(DifferenceSpec(AFile.Path, Left, ACommit.Id,
    AFile.OldPath));
  OpenPage(Page.Id, Page.Title, True);
end;

procedure TTyVcsDesk.HandleOpenLine(const APath: string; ALine: Integer);
begin
  if Assigned(FOnOpenFile) and FileExists(FDesk.FullPath(APath)) then
    FOnOpenFile(FDesk.FullPath(APath), ALine);
end;

procedure TTyVcsDesk.HandleStage(ADifference: TTyDifference;
  AChange: Integer);
begin
  if ADifference.CanStage then
    NoteBegun(FDesk.StageChange(ADifference, AChange), rpaStage)
  else if ADifference.CanUnstage then
    NoteBegun(FDesk.UnstageChange(ADifference, AChange), rpaUnstage);
end;

procedure TTyVcsDesk.HandleWantFiles(AHistory: TTyHistory;
  const ACommit: string);
begin
  FDesk.ReadFiles(AHistory, ACommit);
end;

procedure TTyVcsDesk.HandleMore(AHistory: TTyHistory);
begin
  FDesk.MoreHistory(AHistory);
end;

procedure TTyVcsDesk.HandleMenuChanges(Sender: TObject);
var
  Path: string;
  Staged: Boolean;
begin
  if FFrame.TrySelected(Path, Staged) then
    OpenChange(Path, Staged);
end;

procedure TTyVcsDesk.HandleMenuFile(Sender: TObject);
var
  Path: string;
  Staged: Boolean;
begin
  if FFrame.TrySelected(Path, Staged) then
    HandleOpenLine(Path, 1);
end;

procedure TTyVcsDesk.HandleMenuHistory(Sender: TObject);
var
  Path: string;
  Staged: Boolean;
begin
  if FFrame.TrySelected(Path, Staged) then
    OpenHistory(Path);
end;

procedure TTyVcsDesk.HandleMenuBlame(Sender: TObject);
var
  Path: string;
  Staged: Boolean;
begin
  if FFrame.TrySelected(Path, Staged) then
    OpenBlame(Path, 0);
end;

function ActionTitle(AAction: TTyRepositoryAction): string;
begin
  case AAction of
    rpaFetch: Result := VcsActionFetch;
    rpaPull: Result := VcsActionPull;
    rpaPush: Result := VcsActionPush;
    rpaSwitch: Result := VcsActionSwitch;
    rpaCreateBranch: Result := VcsActionCreate;
    rpaStage: Result := VcsActionStage;
    rpaUnstage: Result := VcsActionUnstage;
  else
    Result := '';
  end;
end;

function TTyVcsDesk.HasRemoteWork(AAction: TTyRepositoryAction): Boolean;
begin
  Result := AAction in [rpaFetch, rpaPull, rpaPush];
end;

procedure TTyVcsDesk.NoteBegun(ABegun: Boolean;
  AAction: TTyRepositoryAction);
begin
  if ABegun and HasRemoteWork(AAction) and Assigned(FOnBegun) then
    FOnBegun(ActionTitle(AAction));
  RefreshBar;
end;

procedure TTyVcsDesk.HandleDone(AAction: TTyRepositoryAction;
  ASucceeded: Boolean; const AText: string);
begin
  RefreshBar;
  if Assigned(FOnEnded) then
    FOnEnded(ActionTitle(AAction), ASucceeded, AText);
  if Assigned(FOnChanged) then
    FOnChanged(Self);
end;

function TTyVcsDesk.CurrentPath(out ALine: Integer): string;
var
  Path: string;
begin
  Result := '';
  ALine := 0;
  if (FDesk.Root = '') then
    Exit;
  if FShown <> '' then
  begin
    if FDesk.PageOf(FShown) is TTyDifference then
      Result := TTyDifference(FDesk.PageOf(FShown)).Spec.Path
    else if FDesk.PageOf(FShown) is TTyHistory then
      Result := TTyHistory(FDesk.PageOf(FShown)).Path
    else if FDesk.PageOf(FShown) is TTyBlamed then
      Result := TTyBlamed(FDesk.PageOf(FShown)).Path;
  end
  else if Assigned(FOnPlace) and FOnPlace(Path, ALine) then
    Result := FDesk.RelativePath(Path);
end;

procedure TTyVcsDesk.RunCommand(const AId: string);
var
  Line: Integer;
  Path: string;
  State: TTyPathState;

  function MayMove: Boolean;
  begin
    Result := not Assigned(FOnMayMove) or FOnMayMove(FDesk.Root);
  end;

begin
  Path := CurrentPath(Line);
  case AId of
    'workbench.git.changes':
      if Path <> '' then
      begin
        PathState(Path, State);
        OpenChange(Path, State.Staged and not State.Unstaged);
      end;
    'workbench.git.nextchange': FDifference.Step(True);
    'workbench.git.previouschange': FDifference.Step(False);
    'workbench.git.stagechange':
      if Assigned(FDifference.Difference) then
        HandleStage(FDifference.Difference, FDifference.Change);
    'workbench.git.fetch': NoteBegun(FDesk.Fetch, rpaFetch);
    'workbench.git.pull':
      if MayMove then
        NoteBegun(FDesk.Pull, rpaPull);
    'workbench.git.push': NoteBegun(FDesk.Push, rpaPush);
    'workbench.git.cancel': FDesk.Cancel;
    'workbench.git.history': OpenHistory('');
    'workbench.git.filehistory':
      if Path <> '' then
        OpenHistory(Path);
    'workbench.git.blame':
      if Path <> '' then
        OpenBlame(Path, Line);
  end;
end;

procedure TTyVcsDesk.AskCommand(const AId: string;
  var AState: TTyCommandState);
var
  Line: Integer;

  procedure Need(AHas: Boolean; const AReason: string);
  begin
    if AHas or not AState.Enabled then
      Exit;
    AState.Enabled := False;
    AState.Reason := AReason;
  end;

begin
  if AId <> 'workbench.git.cancel' then
    Need(Assigned(FSnapshot), VcsNeedsRepository);
  case AId of
    'workbench.git.changes', 'workbench.git.filehistory',
    'workbench.git.blame':
      Need(CurrentPath(Line) <> '', VcsNeedsFile);
    'workbench.git.nextchange':
      begin
        Need(FDifference.Visible, VcsNeedsDifference);
        Need(FDifference.CanStep(True), VcsNoMoreChanges);
      end;
    'workbench.git.previouschange':
      begin
        Need(FDifference.Visible, VcsNeedsDifference);
        Need(FDifference.CanStep(False), VcsNoMoreChanges);
      end;
    'workbench.git.stagechange':
      begin
        Need(FDifference.Visible and Assigned(FDifference.Difference),
          VcsNeedsDifference);
        if AState.Enabled then
          Need(FDifference.Difference.CanStage or
            FDifference.Difference.CanUnstage, VcsNothingToStage);
        Need(FDesk.Action = rpaNone, VcsBusy);
      end;
    'workbench.git.fetch', 'workbench.git.pull', 'workbench.git.push':
      Need(FDesk.Action = rpaNone, VcsBusy);
    'workbench.git.cancel':
      Need(FDesk.Action <> rpaNone, VcsNotBusy);
  end;
end;

procedure TTyVcsDesk.PrepareBranches;
begin
  FDesk.AskBranches;
end;

function TTyVcsDesk.BranchItems(const AQuery: string): TTyPickItems;
begin
  FBranchSeen := FDesk.BranchRevision;
  Result := BranchPickItems(FDesk.Branches, FDesk.BranchesKnown, AQuery);
end;

function TTyVcsDesk.HasBranchNews: Boolean;
begin
  Result := FBranchSeen <> FDesk.BranchRevision;
end;

procedure TTyVcsDesk.ChooseBranch(const AItem: TTyPickItem);
var
  Branch: TTyBranch;
begin
  if Copy(AItem.Id, 1, Length(PickCreatePrefix)) = PickCreatePrefix then
  begin
    NoteBegun(FDesk.CreateBranch(Copy(AItem.Id, Length(PickCreatePrefix) + 1,
      MaxInt)), rpaCreateBranch);
    Exit;
  end;
  for Branch in FDesk.Branches do
    if PickSwitchPrefix + Branch.Name = AItem.Id then
    begin
      if not Branch.Current and (not Assigned(FOnMayMove) or
        FOnMayMove(FDesk.Root)) then
        NoteBegun(FDesk.SwitchTo(Branch), rpaSwitch);
      Exit;
    end;
end;

end.
