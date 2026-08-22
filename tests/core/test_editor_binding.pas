unit test_editor_binding;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry,
  tyfpcode.core.document, tyfpcode.ui.editorview;

type
  TFakeTextSurface = class(TInterfacedObject, ITyTextSurface)
  private
    FText: UnicodeString;
    FReadOnly: Boolean;
    FOnChange: TNotifyEvent;
    FCaretColumn: Integer;
    FCaretLine: Integer;
  public
    function GetText: UnicodeString;
    procedure SetText(const AText: UnicodeString);
    procedure SetReadOnly(AReadOnly: Boolean);
    procedure SetOnChange(AOnChange: TNotifyEvent);
    procedure SetCaretPosition(AColumn, ALine: Integer);
    procedure SimulateUserEdit(const AText: UnicodeString);
    property Text: UnicodeString read FText;
    property ReadOnly: Boolean read FReadOnly;
    property CaretColumn: Integer read FCaretColumn;
    property CaretLine: Integer read FCaretLine;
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
  end;

implementation

function TFakeTextSurface.GetText: UnicodeString;
begin
  Result := FText;
end;

procedure TFakeTextSurface.SetText(const AText: UnicodeString);
begin
  FText := AText;
  if Assigned(FOnChange) then
    FOnChange(Self);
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

procedure RemoveTestTree(const APath: string);
var
  Search: TSearchRec;
  ChildPath: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(APath) + '*', faAnyFile,
    Search) = 0 then
  try
    repeat
      if (Search.Name = '.') or (Search.Name = '..') then
        Continue;
      ChildPath := IncludeTrailingPathDelimiter(APath) + Search.Name;
      if (Search.Attr and faDirectory) <> 0 then
        RemoveTestTree(ChildPath)
      else
      begin
        FileSetAttr(ChildPath, 0);
        DeleteFile(ChildPath);
      end;
    until FindNext(Search) <> 0;
  finally
    FindClose(Search);
  end;
  RemoveDir(APath);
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
  repeat
    FTempDir := IncludeTrailingPathDelimiter(GetTempDir(False)) +
      'tyfpcode-editor-binding-' + IntToStr(GetProcessID) + '-' +
      IntToStr(GetTickCount64) + '-' + IntToStr(Random(MaxInt));
  until not DirectoryExists(FTempDir);
  AssertTrue(ForceDirectories(FTempDir));
  FSurface := TFakeTextSurface.Create;
  FSurfaceRef := FSurface;
  FView := TTyEditorView.Create(FSurfaceRef);
end;

procedure TEditorBindingTests.TearDown;
begin
  FView.Free;
  FView := nil;
  FSurfaceRef := nil;
  FSurface := nil;
  if DirectoryExists(FTempDir) then
    RemoveTestTree(FTempDir);
  inherited TearDown;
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

initialization
  RegisterTest(TEditorBindingTests);

end.
