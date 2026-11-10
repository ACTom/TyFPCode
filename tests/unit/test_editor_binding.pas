unit test_editor_binding;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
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
    property SetTextCount: Integer read FSetTextCount;
  end;

  TEditorBindingTests = class(TTestCase)
  private
    FTempDir: string;
    FSurfaceRef: ITyTextSurface;
    FSurface: TFakeTextSurface;
    FView: TTyEditorView;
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
  end;

implementation

function TFakeTextSurface.GetText: UnicodeString;
begin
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

initialization
  RegisterTest(TEditorBindingTests);

end.
