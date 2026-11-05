unit test_multiviewregistry;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.multiview.registry, test_support;

type
  TMultiViewRegistryTests = class(TTestCase)
  private
    FRoot: string;
    FPath: string;
    FDocument: TTyDocument;
    FViews: TTyDocumentViews;
    function WriteSource(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ThreeViewsOverOneDocumentConvergeOnOneVersion;
    procedure IndependentCaretSelectionFoldSurvivePeerEdit;
    procedure ViewCloseKeepsDocumentAlive;
  end;

implementation

const
  FirstText = 'program first;'#10'begin'#10'end.'#10;
  SecondText = 'program second;'#10'begin'#10'writeln(1);'#10'end.'#10;
  ThirdText = 'program third;'#10'begin'#10'writeln(2);'#10'end.'#10;

procedure TMultiViewRegistryTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-multiview-');
  FPath := WriteSource('first.pas', FirstText);
  FDocument := TTyDocument.Load(FPath);
  FViews := TTyDocumentViews.Create(FDocument);
end;

procedure TMultiViewRegistryTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FViews.Free;
  FViews := nil;
  FDocument.Free;
  FDocument := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the multiview temp directory is removed: ' + FailedPath, Removed);
end;

function TMultiViewRegistryTests.WriteSource(const AName, AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TMultiViewRegistryTests.ThreeViewsOverOneDocumentConvergeOnOneVersion;
var
  FirstId, SecondId, ThirdId: Integer;
  BaseVersion: QWord;
begin
  FirstId := FViews.AttachView(TyDefaultViewState);
  SecondId := FViews.AttachView(TyDefaultViewState);
  ThirdId := FViews.AttachView(TyDefaultViewState);
  AssertEquals('three views are attached', 3, FViews.ViewCount);
  AssertTrue('view ids are distinct', (FirstId <> SecondId) and (SecondId <> ThirdId) and (FirstId <> ThirdId));
  BaseVersion := FDocument.Version;
  FViews.CommitText(FirstId, UnicodeString(SecondText));
  AssertEquals('one commit bumps the document version exactly once', BaseVersion + 1, FDocument.Version);
  AssertEquals('the first view sees the committed text', UnicodeString(SecondText), FViews.SeenText(FirstId));
  AssertEquals('the second view sees the committed text', UnicodeString(SecondText), FViews.SeenText(SecondId));
  AssertEquals('the third view sees the committed text', UnicodeString(SecondText), FViews.SeenText(ThirdId));
  AssertEquals('the first view converges on the document version', FDocument.Version, FViews.SeenVersion(FirstId));
  AssertEquals('the second view converges on the document version', FDocument.Version, FViews.SeenVersion(SecondId));
  AssertEquals('the third view converges on the document version', FDocument.Version, FViews.SeenVersion(ThirdId));
end;

procedure TMultiViewRegistryTests.IndependentCaretSelectionFoldSurvivePeerEdit;
var
  FirstId, SecondId: Integer;
  FirstState, SecondState, Surviving: TTyViewState;
begin
  FirstId := FViews.AttachView(TyDefaultViewState);
  SecondId := FViews.AttachView(TyDefaultViewState);
  FirstState := TyDefaultViewState;
  FirstState.Caret.Line := 1;
  FirstState.Caret.Column := 5;
  FirstState.HasSelection := True;
  FirstState.SelectionStart.Line := 1;
  FirstState.SelectionStart.Column := 1;
  FirstState.SelectionEnd.Line := 1;
  FirstState.SelectionEnd.Column := 5;
  SetLength(FirstState.ExtraCarets, 1);
  FirstState.ExtraCarets[0].Line := 2;
  FirstState.ExtraCarets[0].Column := 3;
  SetLength(FirstState.FoldedRanges, 1);
  FirstState.FoldedRanges[0].StartPos.Line := 2;
  FirstState.FoldedRanges[0].StartPos.Column := 1;
  FirstState.FoldedRanges[0].EndPos.Line := 3;
  FirstState.FoldedRanges[0].EndPos.Column := 1;
  FirstState.Viewport.TopLine := 1;
  FirstState.Viewport.LeftColumn := 1;
  FirstState.WrapEnabled := False;
  FirstState.ZoomPercent := 100;
  FirstState.LeftMargin := 8;
  FirstState.RightMargin := 80;
  FirstState.Focused := True;
  SecondState := TyDefaultViewState;
  SecondState.Caret.Line := 3;
  SecondState.Caret.Column := 2;
  SecondState.HasSelection := False;
  SetLength(SecondState.FoldedRanges, 1);
  SecondState.FoldedRanges[0].StartPos.Line := 1;
  SecondState.FoldedRanges[0].StartPos.Column := 1;
  SecondState.FoldedRanges[0].EndPos.Line := 1;
  SecondState.FoldedRanges[0].EndPos.Column := 9;
  SecondState.Viewport.TopLine := 3;
  SecondState.Viewport.LeftColumn := 2;
  SecondState.WrapEnabled := True;
  SecondState.ZoomPercent := 120;
  SecondState.LeftMargin := 4;
  SecondState.RightMargin := 100;
  SecondState.Focused := False;
  FViews.SetViewState(FirstId, FirstState);
  FViews.SetViewState(SecondId, SecondState);
  FViews.CommitText(FirstId, UnicodeString(ThirdText));
  Surviving := FViews.ViewState(SecondId);
  AssertEquals('peer caret line survives a peer edit', 3, Surviving.Caret.Line);
  AssertEquals('peer caret column survives a peer edit', 2, Surviving.Caret.Column);
  AssertFalse('peer selection flag survives a peer edit', Surviving.HasSelection);
  AssertEquals('peer fold range count survives a peer edit', 1, Length(Surviving.FoldedRanges));
  AssertEquals('peer fold start line survives a peer edit', 1, Surviving.FoldedRanges[0].StartPos.Line);
  AssertEquals('peer fold end column survives a peer edit', 9, Surviving.FoldedRanges[0].EndPos.Column);
  AssertEquals('peer viewport top survives a peer edit', 3, Surviving.Viewport.TopLine);
  AssertTrue('peer wrap survives a peer edit', Surviving.WrapEnabled);
  AssertEquals('peer zoom survives a peer edit', 120, Surviving.ZoomPercent);
  AssertEquals('peer left margin survives a peer edit', 4, Surviving.LeftMargin);
  AssertEquals('peer right margin survives a peer edit', 100, Surviving.RightMargin);
  AssertFalse('peer focus survives a peer edit', Surviving.Focused);
  AssertEquals('the peer still converges on the committed text', UnicodeString(ThirdText), FViews.SeenText(SecondId));
  AssertEquals('the peer still converges on the document version', FDocument.Version, FViews.SeenVersion(SecondId));
end;

procedure TMultiViewRegistryTests.ViewCloseKeepsDocumentAlive;
var
  FirstId, SecondId: Integer;
  VersionBefore: QWord;
begin
  FirstId := FViews.AttachView(TyDefaultViewState);
  SecondId := FViews.AttachView(TyDefaultViewState);
  FViews.CommitText(FirstId, UnicodeString(SecondText));
  FViews.DetachView(FirstId);
  AssertEquals('one view remains after a view close', 1, FViews.ViewCount);
  AssertFalse('the closed view is gone', FViews.HasView(FirstId));
  AssertTrue('the surviving view is kept', FViews.HasView(SecondId));
  AssertNotNull('the document outlives its closed view', FViews.Document);
  AssertEquals('the document keeps the committed text', UnicodeString(SecondText), FViews.Document.Text);
  VersionBefore := FDocument.Version;
  FViews.CommitText(SecondId, UnicodeString(ThirdText));
  AssertEquals('the surviving view still commits exactly once', VersionBefore + 1, FDocument.Version);
  AssertEquals('the surviving view sees its own commit', UnicodeString(ThirdText), FViews.SeenText(SecondId));
end;

initialization
  RegisterTest(TMultiViewRegistryTests);

end.
