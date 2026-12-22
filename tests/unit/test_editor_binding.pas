unit test_editor_binding;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, Math, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.core.textsurface, test_support;

type
  TFakeTextSurface = class(TInterfacedObject, ITyTextSurface)
  private
    FText: UnicodeString;
    FSelectedText: UnicodeString;
    FReadOnly: Boolean;
    FOnChange: TNotifyEvent;
    FCaretColumn: Integer;
    FCaretLine: Integer;
    FReadCount: Integer;
    FSetTextCount: Integer;
  public
    function GetText: UnicodeString;
    function GetSelectedText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure ReplaceTextKeepingView(const AText: UnicodeString);
    procedure SetSelectedText(const AText: UnicodeString);
    procedure SetReadOnly(AReadOnly: Boolean);
    procedure SetOnChange(AOnChange: TNotifyEvent);
    procedure SetCaretPosition(AColumn, ALine: Integer);
    procedure SimulateUserEdit(const AText: UnicodeString);
    property Text: UnicodeString read FText;
    property ReadOnly: Boolean read FReadOnly;
    property CaretColumn: Integer read FCaretColumn;
    property CaretLine: Integer read FCaretLine;
    property ReadCount: Integer read FReadCount;
    property SetTextCount: Integer read FSetTextCount;
  end;

  TEditorBindingTests = class(TTestCase)
  private
    FTempDir: string;
    FSurfaceRef: ITyTextSurface;
    FSurface: TFakeTextSurface;
    FView: TTyEditorView;
    procedure CommitAndRebind(const AText: UnicodeString);
    procedure RefuseAndRebind(const AText: UnicodeString);
    procedure CommitUpperCaseAndRebind(const AText: UnicodeString);
    function LoadDocument(const AName: string;
      const ABytes: RawByteString): TTyDocument;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure BindPushesDocumentTextWithoutChangingDocument;
    procedure UserEditReplacesDocumentTextExactlyOnce;
    procedure ProgrammaticRefreshDoesNotReenterDocument;
    procedure UnsupportedDocumentIsReadOnly;
    procedure NavigateConvertsCompilerCoordinatesAndClampsNonPositiveValues;
    procedure UnbindPreventsSurfaceChangesFromReachingOldDocument;
    procedure UndoAdvancesTheVersionSoTheMirrorIsResent;
    procedure SelectedTextReadsThroughTheSurface;
    procedure BindingAnotherDocumentWithTheSameTextResetsTheSurface;
    procedure RebindingTheSameDocumentAfterTypingKeepsTheSurface;
    procedure ACrLfDocumentIsRecognisedAgainstTheSurfacesLfText;
    procedure TypingReadsTheSurfaceOnce;
    procedure ACommitThatChangesTheTextReachesTheSurface;
    procedure ARefusedCommitPutsTheDocumentBackOnTheSurface;
    procedure LinesAreComparedWhateverTheirEndings;
    procedure ComparingLinesAgreesWithNormalisingBoth;
    procedure ReplacingTextConvertsEveryMixOfEndings;
  end;

implementation

function TFakeTextSurface.GetText: UnicodeString;
begin
  Inc(FReadCount);
  Result := FText;
end;

function TFakeTextSurface.GetSelectedText: UnicodeString;
begin
  Result := FSelectedText;
end;

procedure TFakeTextSurface.SetSelectedText(const AText: UnicodeString);
begin
  FSelectedText := AText;
end;

procedure TFakeTextSurface.SetText(const AText: UnicodeString);
begin
  if FReadOnly then
    Exit;
  Inc(FSetTextCount);
  FText := AText;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TFakeTextSurface.ReplaceTextKeepingView(const AText: UnicodeString);
begin
  SetText(AText);
end;

procedure TFakeTextSurface.SetReadOnly(AReadOnly: Boolean);
begin
  FReadOnly := AReadOnly;
end;

procedure TFakeTextSurface.SetOnChange(AOnChange: TNotifyEvent);
begin
  FOnChange := AOnChange;
end;

procedure TFakeTextSurface.SetCaretPosition(AColumn, ALine: Integer);
begin
  FCaretColumn := AColumn;
  FCaretLine := ALine;
end;

procedure TFakeTextSurface.SimulateUserEdit(const AText: UnicodeString);
begin
  FText := AText;
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure WriteBytes(const APath: string; const ABytes: RawByteString);
var
  Stream: TFileStream;
begin
  Stream := TFileStream.Create(APath, fmCreate);
  try
    if Length(ABytes) > 0 then
      Stream.WriteBuffer(ABytes[1], Length(ABytes));
  finally
    Stream.Free;
  end;
end;

function TEditorBindingTests.LoadDocument(const AName: string;
  const ABytes: RawByteString): TTyDocument;
var
  PathName: string;
begin
  PathName := IncludeTrailingPathDelimiter(FTempDir) + AName;
  WriteBytes(PathName, ABytes);
  Result := TTyDocument.Load(PathName);
end;

procedure TEditorBindingTests.CommitAndRebind(const AText: UnicodeString);
begin
  FView.Document.ReplaceText(AText);
  FView.BindDocument(FView.Document);
end;

procedure TEditorBindingTests.RefuseAndRebind(const AText: UnicodeString);
begin
  FView.BindDocument(FView.Document);
end;

procedure TEditorBindingTests.CommitUpperCaseAndRebind(
  const AText: UnicodeString);
begin
  FView.Document.ReplaceText(UnicodeUpperCase(AText));
  FView.BindDocument(FView.Document);
  FView.BindDocument(FView.Document);
end;

procedure TEditorBindingTests.SetUp;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('tyfpcode-editor-binding-');
  FSurface := TFakeTextSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyEditorView.Create(FSurfaceRef);
end;

procedure TEditorBindingTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the editor binding test tree is removed: ' + FailedPath,
    Removed);
end;

procedure TEditorBindingTests.BindPushesDocumentTextWithoutChangingDocument;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('bind.txt', UTF8String('alpha'#10'beta'));
  try
    FView.BindDocument(Document);

    AssertTrue(FView.Document = Document);
    AssertTrue(FSurface.Text = UnicodeString('alpha'#10'beta'));
    AssertFalse(FSurface.ReadOnly);
    AssertTrue(Document.Version = 0);
    AssertFalse(Document.Modified);
  finally
    Document.Free;
  end;
end;

procedure TEditorBindingTests.UserEditReplacesDocumentTextExactlyOnce;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('edit.txt', UTF8String('old'));
  try
    FView.BindDocument(Document);
    FSurface.SimulateUserEdit(UnicodeString('new'));

    AssertTrue(Document.Text = UnicodeString('new'));
    AssertTrue(Document.Version = 1);
    AssertTrue(Document.Modified);
  finally
    Document.Free;
  end;
end;

procedure TEditorBindingTests.ProgrammaticRefreshDoesNotReenterDocument;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('refresh.txt', UTF8String('first'));
  try
    FView.BindDocument(Document);
    Document.ReplaceText(UnicodeString('second'));
    FView.BindDocument(Document);

    AssertTrue(FSurface.Text = UnicodeString('second'));
    AssertTrue(Document.Version = 1);
  finally
    Document.Free;
  end;
end;

procedure TEditorBindingTests.UnsupportedDocumentIsReadOnly;
var
  Document: TTyDocument;
  UnsupportedBytes: RawByteString;
begin
  UnsupportedBytes := '';
  SetLength(UnsupportedBytes, 1);
  UnsupportedBytes[1] := AnsiChar($81);
  Document := LoadDocument('unsupported.bin', UnsupportedBytes);
  try
    FView.BindDocument(Document);

    AssertTrue(FSurface.ReadOnly);
    AssertTrue(Document.Version = 0);
    AssertFalse(Document.Modified);
  finally
    Document.Free;
  end;
end;

procedure TEditorBindingTests.NavigateConvertsCompilerCoordinatesAndClampsNonPositiveValues;
begin
  FView.NavigateTo(7, 4);
  AssertEquals('Compiler column converted to surface column', 3,
    FSurface.CaretColumn);
  AssertEquals('Compiler line converted to surface line', 6,
    FSurface.CaretLine);

  FView.NavigateTo(0, -3);
  AssertEquals('Non-positive column clamped', 0, FSurface.CaretColumn);
  AssertEquals('Non-positive line clamped', 0, FSurface.CaretLine);
end;

procedure TEditorBindingTests.UnbindPreventsSurfaceChangesFromReachingOldDocument;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('unbind.txt', UTF8String('bound'));
  try
    FView.BindDocument(Document);
    FView.Unbind;
    FSurface.SimulateUserEdit(UnicodeString('detached'));

    AssertNull(FView.Document);
    AssertTrue(FSurface.ReadOnly);
    AssertTrue(Document.Text = UnicodeString('bound'));
    AssertTrue(Document.Version = 0);
    AssertFalse(Document.Modified);
  finally
    Document.Free;
  end;
end;

procedure TEditorBindingTests.UndoAdvancesTheVersionSoTheMirrorIsResent;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('undo.txt', UTF8String('old'));
  try
    FView.BindDocument(Document);
    FSurface.SimulateUserEdit(UnicodeString('new'));
    AssertTrue('an edit advances the version', Document.Version = 1);
    FSurface.SimulateUserEdit(UnicodeString('old'));
    AssertTrue('an undo is a further edit through the same push path',
      Document.Version = 2);
    AssertTrue('the restored text still counts as modified',
      Document.Modified);
    AssertTrue('the mirror sees stale text at the old version',
      Document.Text = UnicodeString('old'));
  finally
    Document.Free;
  end;
end;

procedure TEditorBindingTests.BindingAnotherDocumentWithTheSameTextResetsTheSurface;
var
  First, Second: TTyDocument;
begin
  First := LoadDocument('one.txt', UTF8String('same'));
  Second := LoadDocument('two.txt', UTF8String('same'));
  try
    FView.BindDocument(First);
    FView.BindDocument(Second);
    AssertEquals('each document loads its own text, so undo and caret reset',
      2, FSurface.SetTextCount);
  finally
    FView.Unbind;
    First.Free;
    Second.Free;
  end;
end;

procedure TEditorBindingTests.RebindingTheSameDocumentAfterTypingKeepsTheSurface;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('typing.txt', UTF8String('old'));
  try
    FView.BindDocument(Document);
    FSurface.SimulateUserEdit(UnicodeString('olde'));
    FView.BindDocument(Document);
    AssertEquals('the surface already holds the text, so the caret survives',
      1, FSurface.SetTextCount);
    Document.ReplaceText(UnicodeString('other'));
    FView.BindDocument(Document);
    AssertEquals('changed text is still pushed', 2, FSurface.SetTextCount);
  finally
    FView.Unbind;
    Document.Free;
  end;
end;

procedure TEditorBindingTests.ACrLfDocumentIsRecognisedAgainstTheSurfacesLfText;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('crlf.txt', UTF8String('a'#13#10'b'));
  try
    FView.BindDocument(Document);
    FSurface.SimulateUserEdit(UnicodeString('a'#10'bc'));
    FView.BindDocument(Document);
    AssertEquals('only the first bind loads text', 1, FSurface.SetTextCount);
  finally
    FView.Unbind;
    Document.Free;
  end;
end;

procedure TEditorBindingTests.SelectedTextReadsThroughTheSurface;
begin
  FSurface.SetSelectedText(UnicodeString('DbGrid1.DataSource'));
  AssertTrue('the view exposes the surface selection',
    FView.SelectedText = UnicodeString('DbGrid1.DataSource'));
  FSurface.SetSelectedText(UnicodeString(''));
  AssertTrue('no selection reads empty', FView.SelectedText = UnicodeString(''));
end;

procedure TEditorBindingTests.TypingReadsTheSurfaceOnce;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('once.txt', UTF8String('a'#13#10'b'));
  try
    FView.SetOnCommit(@CommitAndRebind);
    FView.BindDocument(Document);
    FSurface.FReadCount := 0;
    FSurface.SimulateUserEdit(UnicodeString('a'#10'bc'));
    AssertEquals('one edit reads the whole text once', 1,
      FSurface.ReadCount);
    AssertEquals('and pushes nothing back', 1, FSurface.SetTextCount);
    AssertEquals('while the document keeps its endings', 'a'#13#10'bc',
      string(Document.Text));
  finally
    FView.Unbind;
    Document.Free;
  end;
end;

procedure TEditorBindingTests.ACommitThatChangesTheTextReachesTheSurface;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('upper.txt', UTF8String('a'));
  try
    FView.SetOnCommit(@CommitUpperCaseAndRebind);
    FView.BindDocument(Document);
    FSurface.SimulateUserEdit(UnicodeString('ab'));
    AssertEquals('the surface takes the committed text', 'AB',
      string(FSurface.Text));
    AssertEquals('exactly once', 2, FSurface.SetTextCount);
  finally
    FView.Unbind;
    Document.Free;
  end;
end;

procedure TEditorBindingTests.ARefusedCommitPutsTheDocumentBackOnTheSurface;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('refused.txt', UTF8String('a'));
  try
    FView.SetOnCommit(@CommitAndRebind);
    FView.BindDocument(Document);
    FSurface.SimulateUserEdit(UnicodeString('ab'));
    FView.SetOnCommit(@RefuseAndRebind);
    FSurface.SimulateUserEdit(UnicodeString('abc'));
    AssertEquals('the surface shows the document again', 'ab',
      string(FSurface.Text));
    AssertEquals('and the document kept its text', 'ab',
      string(Document.Text));
  finally
    FView.Unbind;
    Document.Free;
  end;
end;

procedure TEditorBindingTests.LinesAreComparedWhateverTheirEndings;

  procedure Check(const AFirst, ASecond: UnicodeString; ASame: Boolean);

    function Shown(const AText: UnicodeString): string;
    begin
      Result := '[' + StringsReplace(string(AText), [#13, #10],
        ['<CR>', '<LF>'], [rfReplaceAll]) + ']';
    end;

  begin
    AssertEquals(Shown(AFirst) + ' against ' + Shown(ASecond), ASame,
      HoldSameLines(AFirst, ASecond));
    AssertEquals(Shown(ASecond) + ' against ' + Shown(AFirst), ASame,
      HoldSameLines(ASecond, AFirst));
  end;

begin
  Check('', '', True);
  Check('a', '', False);
  Check('a'#10'b', 'a'#13#10'b', True);
  Check('a'#10'b', 'a'#13'b', True);
  Check('a'#13#10'b', 'a'#13'b', True);
  Check('a'#13#10, 'a'#10, True);
  Check('a'#13, 'a', False);
  Check('a'#13#10#13#10'b', 'a'#10#10'b', True);
  Check('a'#13#10'b', 'a'#10#10'b', False);
  Check('a'#13#13#10'b', 'a'#10#10'b', True);
  Check('a'#10#13'b', 'a'#10#10'b', True);
  Check('a'#10'b', 'a'#10'c', False);
  Check('a'#10'b', 'a'#10'bc', False);
end;

const
  MixedCharacters: UnicodeString = 'a'#13#10#0#9;

function MixedText(ANumber, ALength: Integer): UnicodeString;
begin
  Result := '';
  while Length(Result) < ALength do
  begin
    Result := Result +
      MixedCharacters[1 + ANumber mod Length(MixedCharacters)];
    ANumber := ANumber div Length(MixedCharacters);
  end;
end;

function WithEndings(const AText, AEnding: UnicodeString): UnicodeString;
var
  Index: Integer;
begin
  Result := '';
  Index := 1;
  while Index <= Length(AText) do
  begin
    if (AText[Index] = #13) or (AText[Index] = #10) then
    begin
      Result := Result + AEnding;
      if (AText[Index] = #13) and (Index < Length(AText)) and
        (AText[Index + 1] = #10) then
        Inc(Index);
    end
    else
      Result := Result + AText[Index];
    Inc(Index);
  end;
end;

procedure TEditorBindingTests.ComparingLinesAgreesWithNormalisingBoth;
var
  First, Second: UnicodeString;
  FirstLength, FirstNumber, SecondLength, SecondNumber: Integer;
begin
  for FirstLength := 0 to 3 do
    for FirstNumber := 0 to 5 ** FirstLength - 1 do
      for SecondLength := 0 to 3 do
        for SecondNumber := 0 to 5 ** SecondLength - 1 do
        begin
          First := MixedText(FirstNumber, FirstLength);
          Second := MixedText(SecondNumber, SecondLength);
          if HoldSameLines(First, Second) <>
            (WithEndings(First, #10) = WithEndings(Second, #10)) then
            Fail(Format('text %d of length %d against text %d of length %d',
              [FirstNumber, FirstLength, SecondNumber, SecondLength]));
        end;
end;

procedure TEditorBindingTests.ReplacingTextConvertsEveryMixOfEndings;

  procedure Check(const AEnding: UnicodeString);
  var
    Document: TTyDocument;
    Number, Size: Integer;
    Text: UnicodeString;
  begin
    Document := LoadDocument('endings.txt', UTF8Encode('a' + AEnding + 'b'));
    try
      for Size := 0 to 6 do
        for Number := 0 to 5 ** Size - 1 do
        begin
          Text := MixedText(Number, Size);
          Document.ReplaceText(Text);
          if Document.Text <> WithEndings(Text, AEnding) then
            Fail(Format('text %d of length %d with an ending of %d',
              [Number, Size, Length(AEnding)]));
        end;
    finally
      Document.Free;
    end;
  end;

begin
  Check(#10);
  Check(#13);
  Check(#13#10);
end;

initialization
  RegisterTest(TEditorBindingTests);

end.
