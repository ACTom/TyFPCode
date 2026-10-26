unit test_multiviewundo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.multiview.registry,
  tyfpcode.multiview.undo, test_support;

type
  TMultiViewUndoTests = class(TTestCase)
  private
    FRoot: string;
    FPath: string;
    FDocument: TTyDocument;
    FViews: TTyDocumentViews;
    FUndo: TTyDocumentUndo;
    function WriteSource(const AName, AText: string): string;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure EditUndoRedoConvergesAllViews;
    procedure SavePointSurvivesUndo;
    procedure RedoAfterNewEditIsRefused;
  end;

implementation

const
  UndoFirstText = 'program first;'#10'begin'#10'end.'#10;
  UndoSecondText = 'program second;'#10'begin'#10'writeln(1);'#10'end.'#10;
  UndoThirdText = 'program third;'#10'begin'#10'writeln(2);'#10'end.'#10;

procedure TMultiViewUndoTests.SetUp;
begin
  inherited SetUp;
  FRoot := CreateTestDirectory('tyfpcode-multiviewundo-');
  FPath := WriteSource('first.pas', UndoFirstText);
  FDocument := TTyDocument.Load(FPath);
  FViews := TTyDocumentViews.Create(FDocument);
  FUndo := TTyDocumentUndo.Create(FDocument, FViews);
end;

procedure TMultiViewUndoTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FUndo.Free;
  FUndo := nil;
  FViews.Free;
  FViews := nil;
  FDocument.Free;
  FDocument := nil;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the multiview undo temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMultiViewUndoTests.WriteSource(const AName, AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TMultiViewUndoTests.EditUndoRedoConvergesAllViews;
var
  FirstId, SecondId, ThirdId: Integer;
begin
  FirstId := FViews.AttachView(TyDefaultViewState);
  SecondId := FViews.AttachView(TyDefaultViewState);
  ThirdId := FViews.AttachView(TyDefaultViewState);
  FUndo.CommitEdit(FirstId, UnicodeString(UndoSecondText));
  AssertTrue('the edit converges the document text',
    FDocument.Text = UnicodeString(UndoSecondText));
  AssertTrue('the edit converges the first view',
    FViews.SeenText(FirstId) = UnicodeString(UndoSecondText));
  AssertTrue('the edit converges the second view',
    FViews.SeenText(SecondId) = UnicodeString(UndoSecondText));
  AssertTrue('the edit converges the third view',
    FViews.SeenText(ThirdId) = UnicodeString(UndoSecondText));
  AssertTrue('the edit converges the first view version',
    FViews.SeenVersion(FirstId) = FDocument.Version);
  AssertTrue('the edit converges the third view version',
    FViews.SeenVersion(ThirdId) = FDocument.Version);
  AssertTrue('an edit can be undone', FUndo.CanUndo);
  FUndo.Undo;
  AssertTrue('undo restores the document text',
    FDocument.Text = UnicodeString(UndoFirstText));
  AssertTrue('undo converges the first view',
    FViews.SeenText(FirstId) = UnicodeString(UndoFirstText));
  AssertTrue('undo converges the second view',
    FViews.SeenText(SecondId) = UnicodeString(UndoFirstText));
  AssertTrue('undo converges the third view',
    FViews.SeenText(ThirdId) = UnicodeString(UndoFirstText));
  AssertTrue('undo converges the second view version',
    FViews.SeenVersion(SecondId) = FDocument.Version);
  AssertTrue('an undone edit can be redone', FUndo.CanRedo);
  FUndo.Redo;
  AssertTrue('redo restores the document text',
    FDocument.Text = UnicodeString(UndoSecondText));
  AssertTrue('redo converges the first view',
    FViews.SeenText(FirstId) = UnicodeString(UndoSecondText));
  AssertTrue('redo converges the second view',
    FViews.SeenText(SecondId) = UnicodeString(UndoSecondText));
  AssertTrue('redo converges the third view',
    FViews.SeenText(ThirdId) = UnicodeString(UndoSecondText));
  AssertTrue('redo converges the third view version',
    FViews.SeenVersion(ThirdId) = FDocument.Version);
end;

procedure TMultiViewUndoTests.SavePointSurvivesUndo;
var
  FirstId, SecondId: Integer;
begin
  FirstId := FViews.AttachView(TyDefaultViewState);
  SecondId := FViews.AttachView(TyDefaultViewState);
  FUndo.CommitEdit(FirstId, UnicodeString(UndoSecondText));
  FUndo.MarkSaved;
  AssertFalse('the save clears the modified flag', FDocument.Modified);
  AssertEquals('the save keeps the history', 2, FUndo.HistoryCount);
  AssertTrue('the save keeps the undo', FUndo.CanUndo);
  FUndo.Undo;
  AssertTrue('undo after save restores the document text',
    FDocument.Text = UnicodeString(UndoFirstText));
  AssertTrue('undo after save converges the second view',
    FViews.SeenText(SecondId) = UnicodeString(UndoFirstText));
  AssertTrue('undo after save converges the version',
    FViews.SeenVersion(SecondId) = FDocument.Version);
  AssertEquals('undo after save keeps the history', 2, FUndo.HistoryCount);
  AssertTrue('undo after save keeps the redo', FUndo.CanRedo);
  AssertTrue('undo after save keeps the saved disk bytes',
    ReadTestFile(FPath) = RawByteString(UndoSecondText));
  FUndo.Redo;
  AssertTrue('redo after save restores the saved text',
    FDocument.Text = UnicodeString(UndoSecondText));
  AssertTrue('redo after save converges the first view',
    FViews.SeenText(FirstId) = UnicodeString(UndoSecondText));
  AssertTrue('redo after save converges the second view',
    FViews.SeenText(SecondId) = UnicodeString(UndoSecondText));
end;

procedure TMultiViewUndoTests.RedoAfterNewEditIsRefused;
var
  FirstId, SecondId: Integer;
  Refused: Boolean;
  RefusalText: string;
begin
  FirstId := FViews.AttachView(TyDefaultViewState);
  SecondId := FViews.AttachView(TyDefaultViewState);
  FUndo.CommitEdit(FirstId, UnicodeString(UndoSecondText));
  FUndo.Undo;
  AssertTrue('an undone edit can be redone before the new edit',
    FUndo.CanRedo);
  FUndo.CommitEdit(SecondId, UnicodeString(UndoThirdText));
  AssertFalse('a new edit clears the redo', FUndo.CanRedo);
  Refused := False;
  RefusalText := '';
  try
    FUndo.Redo;
  except
    on E: Exception do
    begin
      Refused := True;
      RefusalText := E.Message;
    end;
  end;
  AssertTrue('redo after a new edit refuses', Refused);
  AssertTrue('the refusal names the redo',
    Pos('redo', LowerCase(RefusalText)) > 0);
  AssertEquals('the refused redo keeps the history', 2, FUndo.HistoryCount);
  AssertTrue('the refused redo keeps the new text',
    FDocument.Text = UnicodeString(UndoThirdText));
  AssertTrue('the refused redo converges the first view',
    FViews.SeenText(FirstId) = UnicodeString(UndoThirdText));
  AssertTrue('the refused redo converges the second view',
    FViews.SeenText(SecondId) = UnicodeString(UndoThirdText));
  AssertTrue('the refused redo converges the version',
    FViews.SeenVersion(SecondId) = FDocument.Version);
end;

initialization
  RegisterTest(TMultiViewUndoTests);

end.
