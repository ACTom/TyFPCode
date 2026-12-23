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
    procedure TypingIntoALargeDocumentKeepsTheHistorySmall;
    procedure EveryStepRestoresExactlyWhatWasThere;
    procedure UndoRestoresTheRecordedTextAfterAReload;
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

procedure TMultiViewUndoTests.TypingIntoALargeDocumentKeepsTheHistorySmall;
const
  LargeCharacters = 500000;
  TypedCharacters = 100;
  HistoryBudgetBytes = 8 * 1024 * 1024;
var
  Before, Grown: Int64;
  Id, Index: Integer;
  Text: UnicodeString;
begin
  Id := FViews.AttachView(TyDefaultViewState);
  Text := UnicodeString(StringOfChar('x', LargeCharacters));
  FUndo.CommitEdit(Id, Text);
  Before := GetFPCHeapStatus.CurrHeapUsed;
  for Index := 1 to TypedCharacters do
  begin
    Insert('y', Text, LargeCharacters div 2);
    FUndo.CommitEdit(Id, Text);
  end;
  Grown := Int64(GetFPCHeapStatus.CurrHeapUsed) - Before;
  AssertEquals('every character is a step', TypedCharacters + 2,
    FUndo.HistoryCount);
  AssertTrue(Format('%d characters typed into a document of %d keep %d ' +
    'bytes of history', [TypedCharacters, LargeCharacters, Grown]),
    Grown < HistoryBudgetBytes);
end;

procedure TMultiViewUndoTests.EveryStepRestoresExactlyWhatWasThere;
const
  Edits = 400;
  Alphabet: UnicodeString = 'ab'#10;
var
  At, Current, Id, Index, Removed: Integer;
  Reference: array of UnicodeString;
  Text: UnicodeString;
begin
  RandSeed := 20261222;
  Id := FViews.AttachView(TyDefaultViewState);
  SetLength(Reference, 1);
  Reference[0] := FDocument.Text;
  Current := 0;
  for Index := 1 to Edits do
  begin
    case Random(4) of
      0:
        if FUndo.CanUndo then
        begin
          FUndo.Undo;
          Dec(Current);
        end;
      1:
        if FUndo.CanRedo then
        begin
          FUndo.Redo;
          Inc(Current);
        end;
    else
      Text := Reference[Current];
      At := 1 + Random(Length(Text) + 1);
      Removed := Random(6);
      Delete(Text, At, Removed);
      if Random(3) > 0 then
        Insert(Alphabet[1 + Random(Length(Alphabet))] +
          Copy(Text, 1, Random(4)), Text, At);
      FUndo.CommitEdit(Id, Text);
      Inc(Current);
      SetLength(Reference, Current + 1);
      Reference[Current] := Text;
    end;
    AssertEquals(Format('step %d stands where it should', [Index]), Current,
      FUndo.CurrentIndex);
    AssertEquals(Format('step %d keeps every state', [Index]),
      Length(Reference), FUndo.HistoryCount);
    AssertTrue(Format('step %d holds the text of state %d', [Index,
      Current]), FDocument.Text = Reference[Current]);
  end;
  while FUndo.CanUndo do
    FUndo.Undo;
  AssertTrue('undoing everything returns to the start',
    FDocument.Text = Reference[0]);
end;

procedure TMultiViewUndoTests.UndoRestoresTheRecordedTextAfterAReload;
var
  Id: Integer;
begin
  Id := FViews.AttachView(TyDefaultViewState);
  FUndo.CommitEdit(Id, UnicodeString(UndoSecondText));
  FDocument.DiscardAndReload;
  AssertTrue('the reload brings the disk back',
    FDocument.Text = UnicodeString(UndoFirstText));
  WriteTestFile(FPath, 'other'#10);
  FDocument.DiscardAndReload;
  FUndo.Undo;
  AssertTrue('undo restores the recorded text, not a patch of the new one',
    FDocument.Text = UnicodeString(UndoFirstText));
  FUndo.Redo;
  AssertTrue('and so does redo',
    FDocument.Text = UnicodeString(UndoSecondText));
end;

initialization
  RegisterTest(TMultiViewUndoTests);

end.
