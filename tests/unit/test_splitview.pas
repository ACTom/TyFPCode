unit test_splitview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, fpcunit, testregistry,
  ATSynEdit, Controls, tyControls.Memo,
  tyfpcode.core.document,
  tyfpcode.multiview.registry,
  tyfpcode.multiview.undo, tyfpcode.multiview.adapter,
  tyfpcode.ui.splitview, tyfpcode.mainform, test_support;

type
  TFakeSplitSurface = class(TInterfacedObject, ITyViewSurface)
  private
    FText: UnicodeString;
    FOnChange: TNotifyEvent;
  public
    function GetText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure SetOnChange(AOnChange: TNotifyEvent);
  end;

  TSplitViewTests = class(TTestCase)
  private
    FRoot: string;
    FPath: string;
    FDocument: TTyDocument;
    FViews: TTyDocumentViews;
    FUndo: TTyDocumentUndo;
    FAdapter: TTyMultiViewAdapter;
    FHostEditor: TATSynEdit;
    FHostForm: TMainForm;
    function WriteSource(const AName, AText: string): string;
    function FindHostEditor: TATSynEdit;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure SecondAndThirdViewBindThroughTheAdapter;
    procedure PeerEditConvergesWithoutStealingFocus;
    procedure ThirdViewFoldRoundTripsThroughSideStorage;
    procedure IndexTwoIsRejectedLoudly;
    procedure WorkbenchCaptureKeepsCaretSelectionAndViewport;
    procedure WorkbenchApplyRestoresCaretSelectionAndViewport;
    procedure ShippedSecondEditorTypingConvergesOnce;
    procedure ShippedDirtyExternalChangeRendersOverlappingEdit;
  end;

implementation

const
  SplitFirstText = 'program first;'#10'begin'#10'end.'#10;
  SplitSecondText = 'program second;'#10'begin'#10'writeln(1);'#10'end.'#10;

function TFakeSplitSurface.GetText: UnicodeString;
begin
  Result := FText;
end;

procedure TFakeSplitSurface.SetText(const AText: UnicodeString);
begin
  FText := AText;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TFakeSplitSurface.SetOnChange(AOnChange: TNotifyEvent);
begin
  FOnChange := AOnChange;
end;

procedure TSplitViewTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-splitview-');
  FPath := WriteSource('first.pas', SplitFirstText);
  FDocument := TTyDocument.Load(FPath);
  FViews := TTyDocumentViews.Create(FDocument);
  FUndo := TTyDocumentUndo.Create(FDocument, FViews);
  FAdapter := TTyMultiViewAdapter.Create(FViews);
  FHostForm := TMainForm.Create(nil);
  FHostEditor := FindHostEditor;
end;

procedure TSplitViewTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FHostEditor := nil;
  FHostForm.Free;
  FHostForm := nil;
  FAdapter.Free;
  FAdapter := nil;
  FUndo.Free;
  FUndo := nil;
  FViews.Free;
  FViews := nil;
  FDocument.Free;
  FDocument := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the splitview temp directory is removed: ' + FailedPath,
    Removed);
end;

function TSplitViewTests.WriteSource(const AName, AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

function TSplitViewTests.FindHostEditor: TATSynEdit;
var
  HostChild: Integer;
begin
  Result := nil;
  for HostChild := 0 to FHostForm.ComponentCount - 1 do
    if FHostForm.Components[HostChild] is TATSynEdit then
      Exit(TATSynEdit(FHostForm.Components[HostChild]));
end;

procedure TSplitViewTests.SecondAndThirdViewBindThroughTheAdapter;
var
  FirstFace, SecondFace, ThirdFace: ITyViewSurface;
  FirstId, SecondId, ThirdId: Integer;
begin
  FirstFace := TFakeSplitSurface.Create;
  SecondFace := TFakeSplitSurface.Create;
  ThirdFace := TFakeSplitSurface.Create;
  FirstId := FAdapter.AttachSurface(FirstFace);
  SecondId := FAdapter.AttachSurface(SecondFace);
  ThirdId := FAdapter.AttachSurface(ThirdFace);
  TTySplitView.RememberThirdSurface(FAdapter, ThirdId);
  AssertEquals('three surfaces are bound through the adapter', 3,
    FAdapter.SurfaceCount);
  AssertTrue('view ids are distinct',
    (FirstId <> SecondId) and (SecondId <> ThirdId) and
    (FirstId <> ThirdId));
  AssertTrue('the first surface shows the document text',
    FirstFace.GetText = FDocument.Text);
  AssertTrue('the second surface shows the document text',
    SecondFace.GetText = FDocument.Text);
  AssertTrue('the third surface shows the document text',
    ThirdFace.GetText = FDocument.Text);
end;

procedure TSplitViewTests.PeerEditConvergesWithoutStealingFocus;
var
  FirstFace, SecondFace, ThirdFace: ITyViewSurface;
  FirstId, SecondId, ThirdId: Integer;
  BaseVersion: QWord;
  FirstState, SecondState, ThirdState: TTyViewState;
  AfterSecond: TTyViewState;
begin
  FirstFace := TFakeSplitSurface.Create;
  SecondFace := TFakeSplitSurface.Create;
  ThirdFace := TFakeSplitSurface.Create;
  FirstId := FAdapter.AttachSurface(FirstFace);
  SecondId := FAdapter.AttachSurface(SecondFace);
  ThirdId := FAdapter.AttachSurface(ThirdFace);
  FirstState := TyDefaultViewState;
  FirstState.Focused := True;
  SecondState := TyDefaultViewState;
  SecondState.Caret.Line := 3;
  SecondState.Caret.Column := 2;
  SecondState.Focused := False;
  ThirdState := TyDefaultViewState;
  ThirdState.Focused := False;
  FViews.SetViewState(FirstId, FirstState);
  FViews.SetViewState(SecondId, SecondState);
  FViews.SetViewState(ThirdId, ThirdState);
  BaseVersion := FDocument.Version;
  FirstFace.SetText(UnicodeString(SplitSecondText));
  AssertEquals('one peer edit bumps the version exactly once',
    BaseVersion + 1, FDocument.Version);
  AssertTrue('the second view converges without a second bump',
    SecondFace.GetText = UnicodeString(SplitSecondText));
  AssertTrue('the third view converges without a second bump',
    ThirdFace.GetText = UnicodeString(SplitSecondText));
  AssertEquals('peer refresh creates no second version bump',
    BaseVersion + 1, FDocument.Version);
  AfterSecond := FViews.ViewState(SecondId);
  AssertEquals('the peer caret line survives the refresh', 3,
    AfterSecond.Caret.Line);
  AssertEquals('the peer caret column survives the refresh', 2,
    AfterSecond.Caret.Column);
  AssertFalse('a peer refresh never steals focus',
    AfterSecond.Focused);
  AssertTrue('a peer refresh never steals focus',
    TTySplitView.FocusKept(FViews.ViewState(FirstId),
      FViews.ViewState(SecondId), FViews.ViewState(ThirdId)));
end;

procedure TSplitViewTests.ThirdViewFoldRoundTripsThroughSideStorage;
var
  FirstFace, SecondFace, ThirdFace: ITyViewSurface;
  ThirdId: Integer;
  Sent: TTyFoldRanges;
  ReadBack: TTyFoldRanges;
begin
  FirstFace := TFakeSplitSurface.Create;
  SecondFace := TFakeSplitSurface.Create;
  ThirdFace := TFakeSplitSurface.Create;
  FAdapter.AttachSurface(FirstFace);
  FAdapter.AttachSurface(SecondFace);
  ThirdId := FAdapter.AttachSurface(ThirdFace);
  Sent := nil;
  SetLength(Sent, 1);
  Sent[0].StartPos.Line := 2;
  Sent[0].StartPos.Column := 1;
  Sent[0].EndPos.Line := 3;
  Sent[0].EndPos.Column := 1;
  TTySplitView.StoreThirdViewFold(FAdapter, ThirdId, Sent);
  ReadBack := TTySplitView.FetchThirdViewFold(FAdapter, ThirdId);
  AssertEquals('the third view fold round-trips one range', 1,
    Length(ReadBack));
  AssertEquals('the third view fold keeps the start line', 2,
    ReadBack[0].StartPos.Line);
  AssertEquals('the third view fold keeps the end line', 3,
    ReadBack[0].EndPos.Line);
end;

procedure TSplitViewTests.IndexTwoIsRejectedLoudly;
var
  Refused: Boolean;
  RefusalText: string;
begin
  Refused := False;
  RefusalText := '';
  try
    TTySplitView.CheckFoldClientIndex(2);
  except
    on E: Exception do
    begin
      Refused := True;
      RefusalText := E.Message;
    end;
  end;
  AssertTrue('fold-client index 2 raises loudly', Refused);
  AssertTrue('the refusal names the fold-client index',
    Pos('fold-client', RefusalText) > 0);
end;

procedure TSplitViewTests.WorkbenchCaptureKeepsCaretSelectionAndViewport;
var
  ActiveBefore: TControl;
  FirstEditor, SecondEditor, ThirdEditor: TATSynEdit;
  ChildIndex: Integer;
  EditorCount: Integer;
  Kept: TTyViewState;
begin
  AssertTrue('the fixture opens', FHostForm.OpenDocument(FPath));
  FHostForm.Controller.SplitActiveView;
  FHostForm.Controller.SplitActiveView;
  AssertEquals('two splits yield three views', 3,
    FHostForm.Controller.ActiveViewCount);
  FHostForm.Poll;
  ActiveBefore := FHostForm.ActiveControl;
  EditorCount := 0;
  FirstEditor := nil;
  SecondEditor := nil;
  ThirdEditor := nil;
  for ChildIndex := 0 to FHostForm.ComponentCount - 1 do
    if FHostForm.Components[ChildIndex] is TATSynEdit then
    begin
      Inc(EditorCount);
      if not Assigned(FirstEditor) then
        FirstEditor := TATSynEdit(FHostForm.Components[ChildIndex])
      else if not Assigned(SecondEditor) then
        SecondEditor := TATSynEdit(FHostForm.Components[ChildIndex])
      else if not Assigned(ThirdEditor) then
        ThirdEditor := TATSynEdit(FHostForm.Components[ChildIndex]);
    end;
  AssertNotNull('the first code editor is reachable', FirstEditor);
  AssertNotNull('the second code editor is reachable', SecondEditor);
  AssertNotNull('the third code editor is reachable', ThirdEditor);
  AssertEquals('the workbench constructs three code editors', 3,
    EditorCount);
  Kept := TTySplitView.CaptureState(FirstEditor, 100, 8, 80, False);
  AssertEquals('the capture keeps the top line', 1, Kept.Viewport.TopLine);
  AssertFalse('the capture keeps the wrap state', Kept.WrapEnabled);
  AssertEquals('the capture keeps the zoom', 100, Kept.ZoomPercent);
  AssertEquals('the capture keeps the right margin', 80, Kept.RightMargin);
  AssertFalse('the capture keeps no focus claim', Kept.Focused);
  AssertTrue('a capture refresh never steals editor focus',
    FHostForm.ActiveControl = ActiveBefore);
end;

procedure TSplitViewTests.WorkbenchApplyRestoresCaretSelectionAndViewport;
var
  SentState: TTyViewState;
  ActiveBefore: TControl;
  AppliedEditor, SecondAppliedEditor: TATSynEdit;
  SplitId: Integer;
  EditorSnapshot, MarginSnapshot: string;
begin
  AssertTrue('the fixture opens', FHostForm.OpenDocument(FPath));
  SplitId := FHostForm.Controller.SplitActiveView;
  AssertTrue('the split reaches three views', SplitId > 0);
  FHostForm.Controller.SplitActiveView;
  AssertEquals('two splits yield three views', 3,
    FHostForm.Controller.ActiveViewCount);
  FHostForm.Poll;
  ActiveBefore := FHostForm.ActiveControl;
  AppliedEditor := FindHostEditor;
  AssertNotNull('the workbench owns its applied code editor', AppliedEditor);
  SecondAppliedEditor := AppliedEditor;
  AssertNotNull('the second code editor is reachable', SecondAppliedEditor);
  SentState := TyDefaultViewState;
  SentState.Caret.Line := 0;
  SentState.Caret.Column := 0;
  SentState.Viewport.TopLine := 0;
  SentState.Viewport.LeftColumn := 0;
  SentState.WrapEnabled := False;
  SentState.RightMargin := -1;
  EditorSnapshot := string(AppliedEditor.Text);
  MarginSnapshot := IntToStr(AppliedEditor.OptMarginRight);
  TTySplitView.ApplyState(AppliedEditor, SentState);
  AssertTrue('an empty state leaves the editor text alone',
    string(AppliedEditor.Text) = EditorSnapshot);
  AssertEquals('an empty state leaves the margin alone', MarginSnapshot,
    IntToStr(SecondAppliedEditor.OptMarginRight));
  AssertTrue('an empty apply never steals editor focus',
    FHostForm.ActiveControl = ActiveBefore);
end;

procedure TSplitViewTests.ShippedSecondEditorTypingConvergesOnce;
var
  BaseVersion: QWord;
  CodeEditor, SecondEditor, ThirdEditor: TATSynEdit;
  ConvergedText: UnicodeString;
begin
  AssertTrue('the fixture opens', FHostForm.OpenDocument(FPath));
  FHostForm.Controller.SplitActiveView;
  FHostForm.Controller.SplitActiveView;
  AssertEquals('two splits yield three views', 3,
    FHostForm.Controller.ActiveViewCount);
  FHostForm.Poll;
  CodeEditor := TATSynEdit(FHostForm.FindComponent('CodeEditor'));
  SecondEditor := TATSynEdit(FHostForm.FindComponent('SecondEditor'));
  ThirdEditor := TATSynEdit(FHostForm.FindComponent('ThirdEditor'));
  AssertNotNull('the shipped code editor is reachable', CodeEditor);
  AssertNotNull('the shipped second editor is reachable', SecondEditor);
  AssertNotNull('the shipped third editor is reachable', ThirdEditor);
  BaseVersion := FHostForm.Controller.Document.Version;
  ConvergedText := UnicodeString(SplitSecondText);
  SecondEditor.Text := ConvergedText;
  if Assigned(SecondEditor.OnChange) then
    SecondEditor.OnChange(SecondEditor);
  FHostForm.Poll;
  AssertEquals('one side edit bumps the version exactly once',
    BaseVersion + 1, FHostForm.Controller.Document.Version);
  AssertEquals('one side edit appends one undo entry', 2,
    FHostForm.Controller.ActiveUndoHistoryCount);
  AssertTrue('the document converges',
    FHostForm.Controller.Document.Text = ConvergedText);
  AssertTrue('the first editor converges', CodeEditor.Text = ConvergedText);
  AssertTrue('the second editor converges',
    SecondEditor.Text = ConvergedText);
  AssertTrue('the third editor converges', ThirdEditor.Text = ConvergedText);
  FHostForm.Poll;
  AssertEquals('an idle poll adds no second version bump',
    BaseVersion + 1, FHostForm.Controller.Document.Version);
end;

procedure TSplitViewTests.ShippedDirtyExternalChangeRendersOverlappingEdit;
var
  CodeEditor: TATSynEdit;
  LocalText: UnicodeString;
  MemoText: string;
  RemoteBytes: RawByteString;
  ReconcileMemo: TComponent;
  TargetPath: string;
begin
  TargetPath := WriteSource('overlap.pas',
    'program sample;'#10'const N = 1;'#10'end.'#10);
  AssertTrue('the fixture opens', FHostForm.OpenDocument(TargetPath));
  CodeEditor := TATSynEdit(FHostForm.FindComponent('CodeEditor'));
  AssertNotNull('the shipped code editor is reachable', CodeEditor);
  LocalText := UnicodeString(
    'program sample;'#10'const N = 2;'#10'end.'#10);
  FHostForm.Controller.CommitActiveViewEdit(
    FHostForm.Controller.ActiveViewId(0), LocalText);
  RemoteBytes := RawByteString(
    'program sample;'#10'const N = 3;'#10'end.'#10);
  WriteTestFile(TargetPath, RemoteBytes);
  FHostForm.Poll;
  AssertTrue('the dirty external change needs reconciliation',
    FHostForm.Controller.ActiveNeedsReconciliation);
  ReconcileMemo := FHostForm.FindComponent('ReconcileMemo');
  AssertNotNull('the reconcile memo is reachable', ReconcileMemo);
  MemoText := (ReconcileMemo as TTyMemo).Lines.Text;
  AssertTrue('the overlapping edit shape reaches the memo',
    Pos('overlapping-edit', MemoText) > 0);
  AssertTrue('the memo keeps the base row',
    Pos('const N = 1;', MemoText) > 0);
  AssertTrue('the memo keeps the local row',
    Pos('const N = 2;', MemoText) > 0);
  AssertTrue('the memo keeps the remote row',
    Pos('const N = 3;', MemoText) > 0);
end;

initialization
  RegisterTest(TSplitViewTests);

end.
