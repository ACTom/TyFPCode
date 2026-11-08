unit test_sourcecontrol_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.core.documentstore,
  tyfpcode.core.process,
  tyfpcode.core.project, tyfpcode.core.workspacegraph,
  tyfpcode.core.packagehealth,
  tyfpcode.vcs.snapshot, tyfpcode.vcs.gitprovider, tyfpcode.vcs.merge,
  tyfpcode.vcs.registry, tyfpcode.vcs.snapshotrefresh,
  tyfpcode.ui.sourcecontrolview, tyfpcode.ui.mergeview,
  tyfpcode.ui.projectview, tyfpcode.core.treesurface,
  test_controller, test_support, test_tree_support;

type
  TTyIntegerArray = array of Integer;

  TFakeMergeSurface = class(TInterfacedObject, ITyMergeSurface)
  private
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property Rows: TStringList read FRows;
  end;

  TFakeHealthSurface = class(TInterfacedObject, ITyProjectSurface)
  private
    FBeginCount: Integer;
    FEndCount: Integer;
    FRows: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure AppendRow(const AText: string);
    procedure BeginUpdate;
    procedure Clear;
    procedure EndUpdate;
    property BeginCount: Integer read FBeginCount;
    property EndCount: Integer read FEndCount;
    property Rows: TStringList read FRows;
  end;

  TSourceControlViewTests = class(TTestCase)
  private
    function InsertionHunk: TTyDiffHunk;
    function ReplacementHunk: TTyDiffHunk;
    function DemoSnapshot: TTyRepositorySnapshot;
    function Rendered(ASnapshot: TTyRepositorySnapshot;
      out AView: TTySourceControlView): TRecordingTreeSurface;
  published
    procedure ChangesGroupByStagedUnstagedAndConflict;
    procedure AnEmptyGroupIsLeftOut;
    procedure AFileShowsItsStatusLetter;
    procedure ANodeLeadsToItsPathAndSide;
    procedure RenderOfNoRepositorySaysSo;
    procedure ACleanRepositorySaysSo;
    procedure LineSelectionAllowsOnlyAdditiveHunks;
  end;

  TMergeViewTests = class(TTestCase)
  private
    function DemoSnapshot: TTyRepositorySnapshot;
    function DemoSession(ASnapshot: TTyRepositorySnapshot;
      out AProvider: TTyGitProvider): TTyMergeSession;
  published
    procedure RenderShowsBaseOursTheirsAndResult;
    procedure RenderOfNoSessionSaysSo;
    procedure RenderOfAMissingResultSaysSo;
    procedure RowsAreReadableWithoutASurface;
  end;

  TProjectHealthRowsTests = class(TTestCase)
  private
    function DemoProject: TTyProject;
    function MissingSourceFinding: TTyPackageHealthFindings;
  published
    procedure HealthRowsNameThePackageAndItsRepair;
    procedure HealthRowsReportACleanGraph;
    procedure HealthRenderBracketsASingleUpdate;
  end;

  TSnapshotRefreshTests = class(TTestCase)
  private
    FFactory: TFakeProcessFactory;
    FFactoryRef: ITyProcessFactory;
    FWorker: TTySnapshotRefresh;
    function WorktreeDiff: UTF8String;
    procedure DriveWorkerToComplete(const ABranch: string;
      AWriteTreeExit: Integer);
    procedure FeedCurrentStep(const ABranch: string;
      AWriteTreeExit: Integer);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure StartSchedulesTheFirstStepWithoutWaiting;
    procedure CompletionAppliesTheSnapshotOnALaterPoll;
    procedure ReplacementRefreshReplacesTheCachedSnapshot;
    procedure WriteTreeFallbackKeepsTheIndexGeneration;
    procedure FailedStatusCompletesWithAnError;
  end;

  TSourceControlStageTests = class(TTestCase)
  private
    FGitExecutable: string;
    FProvider: TTyGitProvider;
    FRegistry: TTyRepositoryRegistry;
    FRepoRoot: string;
    FStore: TTyDocumentStore;
    FTempDir: string;
    function BaselineNotes: RawByteString;
    function FindHunkWithText(const AHunks: TTyDiffHunkArray;
      const AFragment: string): Integer;
    procedure FindReplacementLine(const ASnapshot: TTyRepositorySnapshot;
      out AFileIndex, AHunkIndex, ALineIndex: Integer);
    function PlusLineIndexes(const AHunk: TTyDiffHunk): TTyIntegerArray;
    function NotesFileName: string;
    function RefreshSnapshot(out AError: string): TTyRepositorySnapshot;
    procedure BuildFixtureRepository;
    procedure RunFixtureGit(const ADirectory: string;
      const AArguments: array of string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure StageSelectedLinesRefusesAReplacementSubset;
    procedure StageSelectedLinesStagesAnAdditiveHunk;
  end;

implementation

constructor TFakeMergeSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeMergeSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeMergeSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeMergeSurface.BeginUpdate;
begin
end;

procedure TFakeMergeSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeMergeSurface.EndUpdate;
begin
end;

constructor TFakeHealthSurface.Create;
begin
  inherited Create;
  FRows := TStringList.Create;
end;

destructor TFakeHealthSurface.Destroy;
begin
  FRows.Free;
  inherited Destroy;
end;

procedure TFakeHealthSurface.AppendRow(const AText: string);
begin
  FRows.Add(AText);
end;

procedure TFakeHealthSurface.BeginUpdate;
begin
  Inc(FBeginCount);
end;

procedure TFakeHealthSurface.Clear;
begin
  FRows.Clear;
end;

procedure TFakeHealthSurface.EndUpdate;
begin
  Inc(FEndCount);
end;

function MakeDiffLine(AKind: Char; const AText: string): TTyDiffLine;
begin
  Result := Default(TTyDiffLine);
  Result.Kind := AKind;
  Result.Text := UTF8String(AText);
end;

function TSourceControlViewTests.InsertionHunk: TTyDiffHunk;
begin
  Result := Default(TTyDiffHunk);
  Result.OldStart := 1;
  Result.OldCount := 1;
  Result.NewStart := 1;
  Result.NewCount := 2;
  SetLength(Result.Lines, 2);
  Result.Lines[0] := MakeDiffLine(' ', 'context');
  Result.Lines[1] := MakeDiffLine('+', 'added-line');
end;

function TSourceControlViewTests.ReplacementHunk: TTyDiffHunk;
begin
  Result := Default(TTyDiffHunk);
  Result.OldStart := 8;
  Result.OldCount := 2;
  Result.NewStart := 8;
  Result.NewCount := 2;
  SetLength(Result.Lines, 3);
  Result.Lines[0] := MakeDiffLine(' ', 'context');
  Result.Lines[1] := MakeDiffLine('-', 'old-line');
  Result.Lines[2] := MakeDiffLine('+', 'new-line');
end;

function TSourceControlViewTests.DemoSnapshot: TTyRepositorySnapshot;
var
  DiffFiles: TTyDiffFileArray;
  EmptyConflicts: TTyConflictStageArray;
  EmptyStaged: TTyDiffFileArray;
  Paths: TTyPathStateArray;
begin
  SetLength(Paths, 3);
  Paths[0] := Default(TTyPathState);
  Paths[0].Path := 'staged.txt';
  Paths[0].IndexCode := 'M';
  Paths[0].WorkTreeCode := ' ';
  Paths[0].Staged := True;
  Paths[1] := Default(TTyPathState);
  Paths[1].Path := 'edited.txt';
  Paths[1].IndexCode := ' ';
  Paths[1].WorkTreeCode := 'M';
  Paths[1].Unstaged := True;
  Paths[2] := Default(TTyPathState);
  Paths[2].Path := 'new.txt';
  Paths[2].IndexCode := '?';
  Paths[2].WorkTreeCode := '?';
  Paths[2].Untracked := True;
  SetLength(DiffFiles, 1);
  DiffFiles[0] := Default(TTyDiffFile);
  DiffFiles[0].Path := 'edited.txt';
  DiffFiles[0].EncodingName := SnapshotEncodingUtf8;
  DiffFiles[0].LineEnding := SnapshotLineEndingLf;
  SetLength(DiffFiles[0].Hunks, 2);
  DiffFiles[0].Hunks[0] := InsertionHunk;
  DiffFiles[0].Hunks[1] := ReplacementHunk;
  SetLength(Paths, 5);
  Paths[3] := Default(TTyPathState);
  Paths[3].Path := 'src/both.pas';
  Paths[3].IndexCode := 'A';
  Paths[3].WorkTreeCode := 'M';
  Paths[3].Staged := True;
  Paths[3].Unstaged := True;
  Paths[4] := Default(TTyPathState);
  Paths[4].Path := 'clash.txt';
  Paths[4].IndexCode := 'U';
  Paths[4].WorkTreeCode := 'U';
  Paths[4].Staged := True;
  Paths[4].Unstaged := True;
  SetLength(EmptyStaged, 0);
  SetLength(EmptyConflicts, 1);
  EmptyConflicts[0].Path := 'clash.txt';
  EmptyConflicts[0].IndexCode := 'U';
  EmptyConflicts[0].WorkTreeCode := 'U';
  Result := TTyRepositorySnapshot.Create('D:\fake-repo', '', 'abc123',
    'main', False, 'idx-1', 'scan-1', Paths, DiffFiles, EmptyStaged, 2, 1,
    '', EmptyConflicts, Now);
end;

function TSourceControlViewTests.Rendered(ASnapshot: TTyRepositorySnapshot;
  out AView: TTySourceControlView): TRecordingTreeSurface;
begin
  Result := TRecordingTreeSurface.Create;
  AView := TTySourceControlView.Create(Result);
  AView.Render(ASnapshot);
end;

procedure TSourceControlViewTests.ChangesGroupByStagedUnstagedAndConflict;
var
  Snapshot: TTyRepositorySnapshot;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTySourceControlView;
  Groups: TTyTreeNodeIds;
begin
  Snapshot := DemoSnapshot;
  Surface := Rendered(Snapshot, View);
  SurfaceRef := Surface;
  try
    Groups := Surface.ChildrenOf(TyNoTreeNode);
    AssertEquals('three groups', 3, Length(Groups));
    AssertEquals('staged first', SourceControlGroupStaged,
      Surface.TextOf(Groups[0]));
    AssertEquals('then changes', SourceControlGroupChanges,
      Surface.TextOf(Groups[1]));
    AssertEquals('then merge changes', SourceControlGroupMerge,
      Surface.TextOf(Groups[2]));
    AssertTrue('groups are expanded', Surface.ExpandedOf(Groups[0]));
    AssertEquals('staged holds staged.txt and src/both.pas', 2,
      Length(Surface.ChildrenOf(Groups[0])));
    AssertEquals('changes hold edited, new and both', 3,
      Length(Surface.ChildrenOf(Groups[1])));
    AssertEquals('merge changes hold the conflict alone', 1,
      Length(Surface.ChildrenOf(Groups[2])));
    AssertTrue('the conflict is named there',
      Pos('clash.txt', Surface.TextOf(Surface.ChildrenOf(Groups[2])[0])) = 1);
  finally
    View.Free;
    Snapshot.Free;
  end;
end;

procedure TSourceControlViewTests.AnEmptyGroupIsLeftOut;
var
  Snapshot: TTyRepositorySnapshot;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTySourceControlView;
  Paths: TTyPathStateArray;
  Diffs: TTyDiffFileArray;
  Conflicts: TTyConflictStageArray;
begin
  SetLength(Paths, 1);
  Paths[0] := Default(TTyPathState);
  Paths[0].Path := 'edited.txt';
  Paths[0].IndexCode := ' ';
  Paths[0].WorkTreeCode := 'M';
  Paths[0].Unstaged := True;
  Diffs := nil;
  Conflicts := nil;
  Snapshot := TTyRepositorySnapshot.Create('D:\fake-repo', '', 'abc123',
    'main', False, 'idx-1', 'scan-1', Paths, Diffs, Diffs, 0, 0, '',
    Conflicts, Now);
  Surface := Rendered(Snapshot, View);
  SurfaceRef := Surface;
  try
    AssertEquals('only the group with entries is shown', 1,
      Length(Surface.ChildrenOf(TyNoTreeNode)));
    AssertEquals('and it is Changes', SourceControlGroupChanges,
      Surface.TextOf(Surface.ChildrenOf(TyNoTreeNode)[0]));
  finally
    View.Free;
    Snapshot.Free;
  end;
end;

procedure TSourceControlViewTests.AFileShowsItsStatusLetter;
var
  Snapshot: TTyRepositorySnapshot;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTySourceControlView;
  Groups: TTyTreeNodeIds;
begin
  Snapshot := DemoSnapshot;
  Surface := Rendered(Snapshot, View);
  SurfaceRef := Surface;
  try
    Groups := Surface.ChildrenOf(TyNoTreeNode);
    AssertEquals('a staged file shows its index letter', 'staged.txt  M',
      Surface.TextOf(Surface.ChildrenOf(Groups[0])[0]));
    AssertEquals('a file in a folder names the folder', 'both.pas  src  A',
      Surface.TextOf(Surface.ChildrenOf(Groups[0])[1]));
    AssertEquals('an untracked file shows U', 'new.txt  U',
      Surface.TextOf(Surface.ChildrenOf(Groups[1])[1]));
    AssertEquals('a conflict shows C', 'clash.txt  C',
      Surface.TextOf(Surface.ChildrenOf(Groups[2])[0]));
    AssertTrue('an added file and a modified one look different',
      Surface.IconOf(Surface.ChildrenOf(Groups[0])[0]) <>
      Surface.IconOf(Surface.ChildrenOf(Groups[0])[1]));
  finally
    View.Free;
    Snapshot.Free;
  end;
end;

procedure TSourceControlViewTests.ANodeLeadsToItsPathAndSide;
var
  Snapshot: TTyRepositorySnapshot;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTySourceControlView;
  Groups: TTyTreeNodeIds;
  Path: string;
  Staged: Boolean;
begin
  Snapshot := DemoSnapshot;
  Surface := Rendered(Snapshot, View);
  SurfaceRef := Surface;
  try
    Groups := Surface.ChildrenOf(TyNoTreeNode);
    AssertTrue('a staged file leads to its path', View.TryPathForNode(
      Surface.ChildrenOf(Groups[0])[1], Path, Staged));
    AssertEquals('the repository path', 'src/both.pas', Path);
    AssertTrue('on the staged side', Staged);
    AssertTrue('the same file under Changes', View.TryPathForNode(
      Surface.ChildrenOf(Groups[1])[2], Path, Staged));
    AssertEquals('is the same path', 'src/both.pas', Path);
    AssertFalse('on the unstaged side', Staged);
    AssertFalse('a group leads nowhere', View.TryPathForNode(Groups[0],
      Path, Staged));
    AssertFalse('nor does no node', View.TryPathForNode(TyNoTreeNode,
      Path, Staged));
  finally
    View.Free;
    Snapshot.Free;
  end;
end;

procedure TSourceControlViewTests.RenderOfNoRepositorySaysSo;
var
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTySourceControlView;
begin
  Surface := Rendered(nil, View);
  SurfaceRef := Surface;
  try
    AssertEquals('one node explains', 1, Surface.Count);
    AssertEquals('there is no repository', SourceControlHeadingEmpty,
      Surface.TextOf(0));
  finally
    View.Free;
  end;
end;

procedure TSourceControlViewTests.ACleanRepositorySaysSo;
var
  Snapshot: TTyRepositorySnapshot;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTySourceControlView;
  Paths: TTyPathStateArray;
  Diffs: TTyDiffFileArray;
  Conflicts: TTyConflictStageArray;
begin
  Paths := nil;
  Diffs := nil;
  Conflicts := nil;
  Snapshot := TTyRepositorySnapshot.Create('D:\fake-repo', '', 'abc123',
    'main', False, 'idx-1', 'scan-1', Paths, Diffs, Diffs, 0, 0, '',
    Conflicts, Now);
  Surface := Rendered(Snapshot, View);
  SurfaceRef := Surface;
  try
    AssertEquals('one node explains', 1, Surface.Count);
    AssertEquals('nothing changed', SourceControlNoChanges, Surface.TextOf(0));
  finally
    View.Free;
    Snapshot.Free;
  end;
end;

procedure TSourceControlViewTests.LineSelectionAllowsOnlyAdditiveHunks;
begin
  AssertTrue('an insertion hunk allows line selection',
    TTySourceControlView.LineSelectionAllowed(InsertionHunk));
  AssertFalse('a replacement hunk stages as a hunk only',
    TTySourceControlView.LineSelectionAllowed(ReplacementHunk));
end;

function TMergeViewTests.DemoSnapshot: TTyRepositorySnapshot;
var
  EmptyConflicts: TTyConflictStageArray;
  EmptyDiffs: TTyDiffFileArray;
  EmptyPaths: TTyPathStateArray;
begin
  SetLength(EmptyPaths, 0);
  SetLength(EmptyDiffs, 0);
  SetLength(EmptyConflicts, 0);
  Result := TTyRepositorySnapshot.Create('D:\fake-repo', '', 'abc123',
    'main', False, 'idx-1', 'scan-1', EmptyPaths, EmptyDiffs, EmptyDiffs,
    0, 0, '', EmptyConflicts, Now);
end;

function TMergeViewTests.DemoSession(ASnapshot: TTyRepositorySnapshot;
  out AProvider: TTyGitProvider): TTyMergeSession;
begin
  AProvider := TTyGitProvider.Create('D:\fake-repo', '', nil);
  Result := TTyMergeSession.Create(AProvider, nil, ASnapshot,
    'notes.txt', 'base-line', 'ours-line', 'theirs-line');
end;

procedure TMergeViewTests.RenderShowsBaseOursTheirsAndResult;
var
  Provider: TTyGitProvider;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
  Surface: TFakeMergeSurface;
  SurfaceRef: ITyMergeSurface;
  View: TTyMergeView;
begin
  Snapshot := DemoSnapshot;
  Session := DemoSession(Snapshot, Provider);
  Surface := TFakeMergeSurface.Create;
  SurfaceRef := Surface;
  View := TTyMergeView.Create(SurfaceRef);
  try
    AssertTrue('the edited result is kept',
      Session.UpdateResult('merged-line'));
    View.Render(Session);
    AssertEquals('the heading names the conflicted path',
      Format(MergeHeadingFormat, ['notes.txt']), Surface.Rows[0]);
    AssertTrue('the base section is shown',
      Surface.Rows.IndexOf(MergeSectionBase) >= 0);
    AssertTrue('the base text is shown',
      Surface.Rows.IndexOf('base-line') >= 0);
    AssertTrue('the ours section is shown',
      Surface.Rows.IndexOf(MergeSectionOurs) >= 0);
    AssertTrue('the ours text is shown',
      Surface.Rows.IndexOf('ours-line') >= 0);
    AssertTrue('the theirs section is shown',
      Surface.Rows.IndexOf(MergeSectionTheirs) >= 0);
    AssertTrue('the theirs text is shown',
      Surface.Rows.IndexOf('theirs-line') >= 0);
    AssertTrue('the result section is shown',
      Surface.Rows.IndexOf(MergeSectionResult) >= 0);
    AssertTrue('the edited result is shown',
      Surface.Rows.IndexOf('merged-line') >= 0);
  finally
    View.Free;
    Session.Free;
    Provider.Free;
    Snapshot.Free;
  end;
end;

procedure TMergeViewTests.RenderOfNoSessionSaysSo;
var
  Surface: TFakeMergeSurface;
  SurfaceRef: ITyMergeSurface;
  View: TTyMergeView;
begin
  Surface := TFakeMergeSurface.Create;
  SurfaceRef := Surface;
  View := TTyMergeView.Create(SurfaceRef);
  try
    View.Render(nil);
    AssertEquals('exactly one row explains the empty state', 1,
      Surface.Rows.Count);
    AssertEquals('the empty state names itself', MergeHeadingEmpty,
      Surface.Rows[0]);
  finally
    View.Free;
  end;
end;

procedure TMergeViewTests.RenderOfAMissingResultSaysSo;
var
  Provider: TTyGitProvider;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
  Surface: TFakeMergeSurface;
  SurfaceRef: ITyMergeSurface;
  View: TTyMergeView;
begin
  Snapshot := DemoSnapshot;
  Session := DemoSession(Snapshot, Provider);
  Surface := TFakeMergeSurface.Create;
  SurfaceRef := Surface;
  View := TTyMergeView.Create(SurfaceRef);
  try
    AssertFalse('no result was supplied yet', Session.HasResult);
    View.Render(Session);
    AssertTrue('the missing result says so',
      Surface.Rows.IndexOf(MergeNoResult) >= 0);
  finally
    View.Free;
    Session.Free;
    Provider.Free;
    Snapshot.Free;
  end;
end;

procedure TMergeViewTests.RowsAreReadableWithoutASurface;
var
  Provider: TTyGitProvider;
  Session: TTyMergeSession;
  Snapshot: TTyRepositorySnapshot;
  Surface: TFakeMergeSurface;
  SurfaceRef: ITyMergeSurface;
  View: TTyMergeView;
begin
  Snapshot := DemoSnapshot;
  Session := DemoSession(Snapshot, Provider);
  Surface := TFakeMergeSurface.Create;
  SurfaceRef := Surface;
  View := TTyMergeView.Create(SurfaceRef);
  try
    Session.UpdateResult('merged-line');
    View.Render(Session);
    AssertEquals('the view keeps what it rendered', Surface.Rows.Count,
      View.RowCount);
    AssertEquals('row zero matches the surface', Surface.Rows[0], View[0]);
  finally
    View.Free;
    Session.Free;
    Provider.Free;
    Snapshot.Free;
  end;
end;

function TProjectHealthRowsTests.DemoProject: TTyProject;
begin
  Result := TTyProject.Create('D:\work\demo\demo.lpi', 'D:\work\demo', '');
  Result.SetTitle('demo');
end;

function TProjectHealthRowsTests.MissingSourceFinding
  : TTyPackageHealthFindings;
var
  Findings: TTyPackageHealthFindings;
begin
  SetLength(Findings, 1);
  Findings[0].Kind := phkMissingSource;
  Findings[0].PackageName := 'Alpha';
  Findings[0].PackagePath := 'D:\fake\alpha.lpk';
  Findings[0].DependencyPath := 'Alpha -> missing.pas';
  Findings[0].Detail := 'The package source is missing: missing.pas in Alpha';
  Findings[0].RepairAction := 'Restore the file or remove it from Alpha';
  Findings[0].BuildRecord := 'record-1';
  Result := Findings;
end;

procedure TProjectHealthRowsTests.HealthRowsNameThePackageAndItsRepair;
var
  Graph: TTyWorkspaceGraph;
  Project: TTyProject;
  Surface: TFakeHealthSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Project := DemoProject;
  Graph := TTyWorkspaceGraph.Create;
  Surface := TFakeHealthSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    View.RenderWorkspaceWithHealth(Project, Graph,
      MissingSourceFinding);
    AssertTrue('the health section is shown',
      Surface.Rows.IndexOf(ProjectHealthSection) >= 0);
    AssertTrue('the finding names its package',
      Pos('Alpha', Surface.Rows[Surface.Rows.Count - 1]) > 0);
    AssertTrue('the finding links its repair action',
      Pos('Restore the file', Surface.Rows[Surface.Rows.Count - 1]) > 0);
  finally
    View.Free;
    Graph.Free;
    Project.Free;
  end;
end;

procedure TProjectHealthRowsTests.HealthRowsReportACleanGraph;
var
  Findings: TTyPackageHealthFindings;
  Graph: TTyWorkspaceGraph;
  Project: TTyProject;
  Surface: TFakeHealthSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  SetLength(Findings, 0);
  Project := DemoProject;
  Graph := TTyWorkspaceGraph.Create;
  Surface := TFakeHealthSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    View.RenderWorkspaceWithHealth(Project, Graph, Findings);
    AssertTrue('a clean graph says so',
      Surface.Rows.IndexOf(ProjectHealthCleanRow) >= 0);
  finally
    View.Free;
    Graph.Free;
    Project.Free;
  end;
end;

procedure TProjectHealthRowsTests.HealthRenderBracketsASingleUpdate;
var
  Graph: TTyWorkspaceGraph;
  Project: TTyProject;
  Surface: TFakeHealthSurface;
  SurfaceRef: ITyProjectSurface;
  View: TTyProjectView;
begin
  Project := DemoProject;
  Graph := TTyWorkspaceGraph.Create;
  Surface := TFakeHealthSurface.Create;
  SurfaceRef := Surface;
  View := TTyProjectView.Create(SurfaceRef);
  try
    View.RenderWorkspaceWithHealth(Project, Graph,
      MissingSourceFinding);
    AssertEquals('one logical render begins a single update', 1,
      Surface.BeginCount);
    AssertEquals('one logical render ends a single update', 1,
      Surface.EndCount);
  finally
    View.Free;
    Graph.Free;
    Project.Free;
  end;
end;

procedure TSnapshotRefreshTests.SetUp;
begin
  inherited SetUp;
  FFactory := TFakeProcessFactory.Create;
  FFactoryRef := FFactory;
  FWorker := TTySnapshotRefresh.Create(FFactoryRef, 'D:\fake-repo',
    'git.exe');
end;

procedure TSnapshotRefreshTests.TearDown;
begin
  FWorker.Free;
  FWorker := nil;
  FFactoryRef := nil;
  FFactory := nil;
  inherited TearDown;
end;

function TSnapshotRefreshTests.WorktreeDiff: UTF8String;
begin
  Result := 'diff --git a/edited.txt b/edited.txt'#10 +
    '--- a/edited.txt'#10 +
    '+++ b/edited.txt'#10 +
    '@@ -1,1 +1,2 @@'#10 +
    ' context'#10 +
    '+added-line'#10;
end;

procedure TSnapshotRefreshTests.FeedCurrentStep(const ABranch: string;
  AWriteTreeExit: Integer);
var
  Args: TProcessArguments;
  Runner: TFakeProcessRunner;
begin
  Runner := FFactory.LastRunner;
  AssertNotNull('a runner is scheduled for the refresh step', Runner);
  Args := Runner.Spec.Arguments;
  AssertTrue('the refresh step names git', Length(Args) > 1);
  AssertEquals('a background refresh must never hold the index lock, or ' +
    'closing the Workbench can leave it behind', '--no-optional-locks',
    Args[0]);
  Args := Copy(Args, 1, Length(Args) - 1);
  if Args[0] = 'status' then
    Runner.QueueChunk(' M edited.txt'#0'?? new.txt'#0)
  else if Args[0] = 'rev-parse' then
    Runner.QueueChunk('abc123def'#10 + UTF8String(ABranch) + #10)
  else if Args[0] = 'write-tree' then
  begin
    if AWriteTreeExit = 0 then
      Runner.QueueChunk(
        'treeoid0123456789abcdef0123456789abcdef01'#10);
  end
  else if Args[0] = 'diff' then
  begin
    if (Length(Args) > 1) and (Args[1] = '--cached') then
      Runner.QueueChunk('')
    else
      Runner.QueueChunk(WorktreeDiff);
  end
  else if Args[0] = 'rev-list' then
    Runner.QueueChunk('1'#9'2'#10)
  else
    Fail('the refresh step names a known git command: ' + Args[0]);
  if Args[0] = 'write-tree' then
    Runner.QueueExit(AWriteTreeExit)
  else
    Runner.QueueExit(0);
  FWorker.Poll;
end;

procedure TSnapshotRefreshTests.DriveWorkerToComplete(
  const ABranch: string; AWriteTreeExit: Integer);
var
  Guard: Integer;
begin
  Guard := 0;
  while FWorker.Phase = srpRunning do
  begin
    if Guard >= 20 then
      Fail('the refresh worker stalls instead of completing');
    Inc(Guard);
    FeedCurrentStep(ABranch, AWriteTreeExit);
  end;
end;

procedure TSnapshotRefreshTests.StartSchedulesTheFirstStepWithoutWaiting;
begin
  FWorker.Start;
  AssertTrue('starting schedules the first step',
    FWorker.Phase = srpRunning);
  AssertNull('no snapshot is cached before completion',
    FWorker.Snapshot);
  AssertEquals('exactly one step is scheduled', 1,
    FFactory.CreatedCount);
  FWorker.Poll;
  AssertTrue('an unfinished step keeps running',
    FWorker.Phase = srpRunning);
  AssertNull('an unfinished step caches nothing', FWorker.Snapshot);
  AssertEquals('an unfinished step spawns nothing further', 1,
    FFactory.CreatedCount);
end;

procedure TSnapshotRefreshTests.CompletionAppliesTheSnapshotOnALaterPoll;
begin
  FWorker.Start;
  DriveWorkerToComplete('main', 0);
  AssertTrue('the worker completes', FWorker.Phase = srpComplete);
  AssertEquals('a completed refresh names no error', '', FWorker.Error);
  AssertNotNull('completion caches a snapshot', FWorker.Snapshot);
  AssertEquals('the cached snapshot names the branch', 'main',
    string(FWorker.Snapshot.Branch));
  AssertEquals('the cached snapshot names ahead', 2,
    FWorker.Snapshot.Ahead);
  AssertEquals('the cached snapshot names behind', 1,
    FWorker.Snapshot.Behind);
  AssertTrue('the cached snapshot lists the edited path',
    FWorker.Snapshot.FindPath('edited.txt') >= 0);
  AssertTrue('the cached snapshot lists the untracked path',
    FWorker.Snapshot.FindPath('new.txt') >= 0);
  AssertEquals('the cached snapshot carries the worktree diff', 1,
    Length(FWorker.Snapshot.DiffFiles));
end;

procedure TSnapshotRefreshTests.ReplacementRefreshReplacesTheCachedSnapshot;
var
  First: TTyRepositorySnapshot;
begin
  FWorker.Start;
  DriveWorkerToComplete('main', 0);
  First := FWorker.Snapshot;
  AssertNotNull('the first refresh caches a snapshot', First);
  FWorker.Start;
  DriveWorkerToComplete('feature', 0);
  AssertTrue('a replacement refresh swaps the cached snapshot',
    FWorker.Snapshot <> First);
  AssertEquals('the swapped cache carries the new branch', 'feature',
    string(FWorker.Snapshot.Branch));
end;

procedure TSnapshotRefreshTests.WriteTreeFallbackKeepsTheIndexGeneration;
begin
  FWorker.Start;
  DriveWorkerToComplete('main', 1);
  AssertTrue('the fallback completes', FWorker.Phase = srpComplete);
  AssertNotNull('the fallback caches a snapshot', FWorker.Snapshot);
  AssertTrue('the fallback generation names the cached diff',
    Pos(':cached:', FWorker.Snapshot.IndexGeneration) > 0);
end;

procedure TSnapshotRefreshTests.FailedStatusCompletesWithAnError;
begin
  FWorker.Start;
  FFactory.LastRunner.QueueExit(1);
  FWorker.Poll;
  AssertTrue('a failed refresh still completes',
    FWorker.Phase = srpComplete);
  AssertNull('a failed refresh keeps no snapshot', FWorker.Snapshot);
  AssertTrue('a failed refresh names its reason', FWorker.Error <> '');
end;

function TSourceControlStageTests.BaselineNotes: RawByteString;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to 10 do
    Result := Result + 'row ' + IntToStr(I) + #10;
end;

function TSourceControlStageTests.NotesFileName: string;
begin
  Result := IncludeTrailingPathDelimiter(FRepoRoot) + 'notes.txt';
end;

function TSourceControlStageTests.FindHunkWithText(
  const AHunks: TTyDiffHunkArray; const AFragment: string): Integer;
var
  HunkIndex, LineIndex: Integer;
begin
  for HunkIndex := 0 to High(AHunks) do
    for LineIndex := 0 to High(AHunks[HunkIndex].Lines) do
      if Pos(AFragment,
        string(AHunks[HunkIndex].Lines[LineIndex].Text)) > 0 then
        Exit(HunkIndex);
  Result := -1;
end;

function TSourceControlStageTests.PlusLineIndexes(
  const AHunk: TTyDiffHunk): TTyIntegerArray;
var
  Indexes: TTyIntegerArray;
  LineIndex: Integer;
begin
  SetLength(Indexes, 0);
  for LineIndex := 0 to High(AHunk.Lines) do
    if AHunk.Lines[LineIndex].Kind = '+' then
    begin
      SetLength(Indexes, Length(Indexes) + 1);
      Indexes[High(Indexes)] := LineIndex;
    end;
  Result := Indexes;
end;

procedure TSourceControlStageTests.FindReplacementLine(
  const ASnapshot: TTyRepositorySnapshot;
  out AFileIndex, AHunkIndex, ALineIndex: Integer);
var
  FileIndex, HunkIndex, LineIndex: Integer;
begin
  AFileIndex := -1;
  AHunkIndex := -1;
  ALineIndex := -1;
  for FileIndex := 0 to High(ASnapshot.DiffFiles) do
    for HunkIndex := 0 to High(ASnapshot.DiffFiles[FileIndex].Hunks) do
      for LineIndex := 0 to
        High(ASnapshot.DiffFiles[FileIndex].Hunks[HunkIndex].Lines) do
        if (ASnapshot.DiffFiles[FileIndex].Hunks[HunkIndex].Lines[
          LineIndex].Kind = '+') and
          (Pos('changed-row-5', string(
            ASnapshot.DiffFiles[FileIndex].Hunks[HunkIndex].Lines[
            LineIndex].Text)) > 0) then
        begin
          AFileIndex := FileIndex;
          AHunkIndex := HunkIndex;
          ALineIndex := LineIndex;
          Exit;
        end;
end;

procedure TSourceControlStageTests.RunFixtureGit(const ADirectory: string;
  const AArguments: array of string);
var
  Deadline: QWord;
  Full: TProcessArguments;
  I: Integer;
  Session: TTyProcessTreeSession;
  Spec: TProcessSpec;
begin
  SetLength(Full, Length(AArguments) + 8);
  Full[0] := '-c';
  Full[1] := 'core.autocrlf=false';
  Full[2] := '-c';
  Full[3] := 'user.email=tyfpcode@example.invalid';
  Full[4] := '-c';
  Full[5] := 'user.name=TyFPCode Fixture';
  Full[6] := '-c';
  Full[7] := 'commit.gpgsign=false';
  for I := 0 to High(AArguments) do
    Full[8 + I] := AArguments[I];
  Spec.Executable := FGitExecutable;
  Spec.Arguments := Full;
  Spec.WorkingDirectory := ADirectory;
  Spec.MaxBufferedBytes := 0;
  Spec.KeepInputOpen := False;
  Session := TTyProcessTreeSession.Create;
  try
    Session.Start(Spec);
    Deadline := GetTickCount64 + QWord(15000);
    while Session.Running do
    begin
      Session.Poll;
      if Session.Running then
      begin
        if GetTickCount64 >= Deadline then
          Fail('the fixture git command timed out in ' + ADirectory);
        Sleep(5);
      end;
    end;
    Session.Poll;
    AssertEquals('the fixture git command succeeds in ' + ADirectory,
      0, Session.ExitCode);
  finally
    Session.Free;
  end;
end;

procedure TSourceControlStageTests.BuildFixtureRepository;
begin
  FRepoRoot := IncludeTrailingPathDelimiter(FTempDir) + 'repo';
  if not ForceDirectories(FRepoRoot) then
    Fail('the fixture root cannot be created: ' + FRepoRoot);
  WriteTestFile(NotesFileName, BaselineNotes);
  RunFixtureGit(FRepoRoot, ['init', '-b', 'main']);
  RunFixtureGit(FRepoRoot, ['config', 'user.email',
    'tyfpcode@example.invalid']);
  RunFixtureGit(FRepoRoot, ['config', 'user.name', 'TyFPCode Fixture']);
  RunFixtureGit(FRepoRoot, ['config', 'commit.gpgsign', 'false']);
  RunFixtureGit(FRepoRoot, ['config', 'core.autocrlf', 'false']);
  RunFixtureGit(FRepoRoot, ['add', '-A']);
  RunFixtureGit(FRepoRoot, ['commit', '-m', 'baseline']);
end;

procedure TSourceControlStageTests.SetUp;
begin
  inherited SetUp;
  FGitExecutable := FileSearch(GitDefaultExecutable,
    SysUtils.GetEnvironmentVariable('PATH'));
  AssertTrue('git.exe is required for the stage suite',
    FGitExecutable <> '');
  FTempDir := CreateTestDirectory('tyfpcode stage ');
  BuildFixtureRepository;
  FRegistry := TTyRepositoryRegistry.Create(FGitExecutable);
  FStore := TTyDocumentStore.Create;
  FProvider := TTyGitProvider.Create(FRepoRoot, FGitExecutable, FStore);
end;

procedure TSourceControlStageTests.TearDown;
var
  FailedPath: string;
begin
  FProvider.Free;
  FProvider := nil;
  FStore.Free;
  FStore := nil;
  FRegistry.Free;
  FRegistry := nil;
  AssertTrue('the stage test tree is removed: ' + FailedPath,
    RemoveTestTree(FTempDir, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath));
  inherited TearDown;
end;

function TSourceControlStageTests.RefreshSnapshot(
  out AError: string): TTyRepositorySnapshot;
var
  Repository: TTyGitRepository;
begin
  if not FRegistry.TryFind(FRepoRoot, Repository) then
  begin
    FRegistry.Discover(FRepoRoot);
    if not FRegistry.TryFind(FRepoRoot, Repository) then
      Fail('the fixture repository is discovered');
  end;
  Result := Repository.Refresh(AError);
end;

procedure TSourceControlStageTests.StageSelectedLinesRefusesAReplacementSubset;
var
  ErrorText: string;
  FileIndex, HunkIndex, LineIndex: Integer;
  LineIndexes: array of Integer;
  Snapshot: TTyRepositorySnapshot;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTySourceControlView;
begin
  WriteTestFile(NotesFileName,
    'row 1'#10'row 2'#10'row 3'#10'row 4'#10'changed-row-5'#10 +
    'row 6'#10'row 7'#10'row 8'#10'row 9'#10'row 10'#10);
  Snapshot := RefreshSnapshot(ErrorText);
  AssertEquals('the fixture refresh succeeds', '', ErrorText);
  FileIndex := -1;
  HunkIndex := -1;
  LineIndex := -1;
  FindReplacementLine(Snapshot, FileIndex, HunkIndex, LineIndex);
  AssertTrue('the replacement hunk is found', HunkIndex >= 0);
  SetLength(LineIndexes, 1);
  LineIndexes[0] := LineIndex;
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTySourceControlView.Create(SurfaceRef);
  try
    AssertFalse('a replacement subset is refused',
      View.StageSelectedLines(Snapshot,
        Snapshot.DiffFiles[FileIndex].Path, HunkIndex, LineIndexes,
        FProvider, ErrorText));
    AssertEquals('the refusal names the additive-only rule', 1,
      Pos(SourceControlLineSelectionRefusedPrefix, ErrorText));
  finally
    View.Free;
  end;
end;

procedure TSourceControlStageTests.StageSelectedLinesStagesAnAdditiveHunk;
var
  ErrorText: string;
  HunkIndex: Integer;
  LineIndexes: array of Integer;
  Snapshot: TTyRepositorySnapshot;
  Staged: TTyRepositorySnapshot;
  Surface: TRecordingTreeSurface;
  SurfaceRef: ITyTreeSurface;
  View: TTySourceControlView;
begin
  WriteTestFile(NotesFileName,
    'row 1'#10'row 2'#10'row 3'#10'inserted-a'#10'inserted-b'#10 +
    'row 4'#10'row 5'#10'row 6'#10'row 7'#10'row 8'#10'row 9'#10 +
    'row 10'#10);
  Snapshot := RefreshSnapshot(ErrorText);
  AssertEquals('the fixture refresh succeeds', '', ErrorText);
  AssertEquals('one worktree file changed', 1,
    Length(Snapshot.DiffFiles));
  HunkIndex := FindHunkWithText(Snapshot.DiffFiles[0].Hunks,
    'inserted-a');
  AssertTrue('the insertion hunk is found', HunkIndex >= 0);
  LineIndexes := PlusLineIndexes(
    Snapshot.DiffFiles[0].Hunks[HunkIndex]);
  AssertEquals('both inserted lines are selected', 2,
    Length(LineIndexes));
  Surface := TRecordingTreeSurface.Create;
  SurfaceRef := Surface;
  View := TTySourceControlView.Create(SurfaceRef);
  try
    AssertTrue('an additive hunk stages its lines',
      View.StageSelectedLines(Snapshot, 'notes.txt', HunkIndex,
        LineIndexes, FProvider, ErrorText));
  finally
    View.Free;
  end;
  Staged := RefreshSnapshot(ErrorText);
  AssertEquals('the restage refresh succeeds', '', ErrorText);
  AssertEquals('one staged file carries the lines', 1,
    Length(Staged.StagedFiles));
  AssertEquals('the staged path is kept', 'notes.txt',
    string(Staged.StagedFiles[0].Path));
end;

initialization
  RegisterTest(TSourceControlViewTests);
  RegisterTest(TMergeViewTests);
  RegisterTest(TProjectHealthRowsTests);
  RegisterTest(TSnapshotRefreshTests);
  RegisterTest(TSourceControlStageTests);

end.
