unit test_editor_surface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, fpcunit, testregistry, ATSynEdit, ATSynEdit_Commands,
  tyfpcode.core.document, tyfpcode.core.textsurface, tyfpcode.ui.editorview, tyfpcode.ui.editorchange,
  test_support;

type
  TEditorSurfaceTests = class(TTestCase)
  private
    FEditor: TATSynEdit;
    FHost: TForm;
    FTempDir: string;
    FView: TTyEditorView;
    function LoadDocument(const AName: string;
      const ABytes: RawByteString): TTyDocument;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure BindDocumentFillsTheRealEditor;
    procedure ReadOnlyEditorRejectsTextAssignment;
    procedure UnsupportedDocumentLeavesTheRealEditorReadOnly;
    procedure ADocumentShownAgainKeepsItsPlaceAndItsUndo;
    procedure ADocumentChangedMeanwhileShowsItsNewText;
    procedure AForgottenDocumentLeavesNothingBehind;
    procedure ANewTextIsTakenAsOneStep;
  end;

implementation

const
  SampleProgram =
    'program surfaceprobe;'#13#10 +
    'begin'#13#10 +
    '  WriteLn(''TYFPCODE'');'#13#10 +
    'end.'#13#10;
  SampleProgramLineCount = 5;

function TEditorSurfaceTests.LoadDocument(const AName: string;
  const ABytes: RawByteString): TTyDocument;
var
  PathName: string;
begin
  PathName := IncludeTrailingPathDelimiter(FTempDir) + AName;
  WriteTestFile(PathName, ABytes);
  Result := TTyDocument.Load(PathName);
end;

procedure TEditorSurfaceTests.SetUp;
begin
  inherited SetUp;
  FTempDir := CreateTestDirectory('tyfpcode-editor-surface-');
  FHost := TForm.CreateNew(nil);
  FEditor := TATSynEdit.Create(FHost);
  FEditor.Parent := FHost;
  FEditor.OptUndoForCaretJump := False;
  FView := MakeEditorView(FEditor);
end;

procedure TEditorSurfaceTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
begin
  FView.Free;
  FView := nil;
  FEditor := nil;
  FHost.Free;
  FHost := nil;
  Removed := RemoveTestTree(FTempDir,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the editor surface test tree is removed: ' + FailedPath,
    Removed);
end;

procedure TEditorSurfaceTests.BindDocumentFillsTheRealEditor;
var
  Document: TTyDocument;
begin
  Document := LoadDocument('surfaceprobe.lpr', SampleProgram);
  try
    FView.BindDocument(Document);

    AssertEquals('the bound document fills every editor line',
      SampleProgramLineCount, FEditor.Strings.Count);
    AssertTrue('the bound document text reaches the editor',
      Pos('TYFPCODE', FEditor.Text) > 0);
    AssertFalse('a supported document leaves the editor writable',
      FEditor.ModeReadOnly);
  finally
    Document.Free;
  end;
end;

procedure TEditorSurfaceTests.ReadOnlyEditorRejectsTextAssignment;
begin
  FEditor.ModeReadOnly := True;
  FEditor.Text := UnicodeString(SampleProgram);

  AssertEquals('a read-only editor swallows an assigned text', 1,
    FEditor.Strings.Count);
end;

procedure TEditorSurfaceTests.UnsupportedDocumentLeavesTheRealEditorReadOnly;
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

    AssertTrue('an unsupported document leaves the editor read-only',
      FEditor.ModeReadOnly);
    AssertTrue('an unsupported document leaves the document unversioned',
      Document.Version = 0);
  finally
    Document.Free;
  end;
end;

procedure TEditorSurfaceTests.ADocumentShownAgainKeepsItsPlaceAndItsUndo;
var
  First, Second: TTyDocument;
begin
  First := LoadDocument('first.pas', 'one'#10'two'#10'three'#10);
  Second := LoadDocument('second.pas', 'other'#10);
  try
    FView.BindDocument(First);
    AssertEquals('nothing to undo in a file just opened', 0,
      FEditor.UndoCount);
    FEditor.DoCaretSingle(2, 1);
    FEditor.TextInsertAtCarets('x', False, False, False);
    AssertEquals('the document follows', 'one'#10'twxo'#10'three'#10,
      UTF8Encode(First.Text));
    FView.BindDocument(Second);
    AssertEquals('the other one is shown', 'other',
      UTF8Encode(FEditor.Strings.Lines[0]));
    AssertEquals('without the first one''s undo', 0, FEditor.UndoCount);
    FView.BindDocument(First);
    AssertEquals('the caret is where it was', 1, FEditor.Carets[0].PosY);
    AssertEquals('to the letter', 3, FEditor.Carets[0].PosX);
    FEditor.DoCommand(cCommand_Undo, TATCommandInvoke.MenuMain);
    AssertEquals('and the change can be undone', 'one'#10'two'#10'three'#10,
      UTF8Encode(First.Text));
  finally
    FreeAndNil(FView);
    Second.Free;
    First.Free;
  end;
end;

procedure TEditorSurfaceTests.ADocumentChangedMeanwhileShowsItsNewText;
var
  First, Second: TTyDocument;
begin
  First := LoadDocument('first.pas', 'one'#10'two'#10'three'#10);
  Second := LoadDocument('second.pas', 'other'#10);
  try
    FView.BindDocument(First);
    FEditor.DoCaretSingle(1, 2);
    FView.BindDocument(Second);
    First.ReplaceText('one'#10);
    FView.BindDocument(First);
    AssertEquals('one', UTF8Encode(FEditor.Strings.Lines[0]));
    AssertTrue('the caret stays inside', FEditor.Carets[0].PosY <= 1);
    AssertEquals('the text is not changed by showing it', 'one'#10,
      UTF8Encode(First.Text));
  finally
    FreeAndNil(FView);
    Second.Free;
    First.Free;
  end;
end;

procedure TEditorSurfaceTests.AForgottenDocumentLeavesNothingBehind;
var
  First, Second: TTyDocument;
begin
  First := LoadDocument('first.pas', 'one'#10'two'#10);
  Second := LoadDocument('second.pas', 'other'#10);
  try
    FView.BindDocument(First);
    FEditor.DoCaretSingle(1, 1);
    FView.Forget(First);
    AssertNull('it is no longer shown', FView.Document);
    AssertTrue('and cannot be typed into', FEditor.ModeReadOnly);
    FView.BindDocument(Second);
    AssertEquals('other', UTF8Encode(FEditor.Strings.Lines[0]));
    FView.BindDocument(First);
    AssertEquals('it starts anew', 0, FEditor.Carets[0].PosY);
  finally
    FreeAndNil(FView);
    Second.Free;
    First.Free;
  end;
end;

procedure TEditorSurfaceTests.ANewTextIsTakenAsOneStep;
const
  Before = 'one'#10'two'#10'three'#10'four'#10;
  Texts: array[0..8] of string = ('one'#10'2'#10'three'#10'four'#10,
    'one'#10'two'#10'new'#10'newer'#10'three'#10'four'#10,
    'one'#10'four'#10, 'zero'#10'one'#10'two'#10'three'#10'four'#10,
    'one'#10'two'#10'three'#10'four'#10'five'#10, 'one'#10'two'#10'three',
    'one'#10'two'#10'three'#10'four', 'x',
    'one'#10'2'#10'three'#10'4'#10'5'#10);
var
  Index: Integer;
  Steps: Integer;
begin
  FEditor.ModeReadOnly := False;
  for Index := 0 to High(Texts) do
  begin
    FEditor.Text := Before;
    FEditor.Strings.ClearUndo;
    FEditor.DoCaretSingle(1, 0);
    TakeEditorText(FEditor, UTF8Decode(Texts[Index]));
    AssertEquals('the text ' + IntToStr(Index), Texts[Index],
      StringReplace(UTF8Encode(FEditor.Text), #13, '', [rfReplaceAll]));
    AssertTrue('the caret stays on the first line or follows it',
      FEditor.Carets[0].PosY <= 1);
    Steps := 0;
    while (FEditor.UndoCount > 0) and (Steps < 9) do
    begin
      FEditor.DoCommand(cCommand_Undo, TATCommandInvoke.MenuMain);
      Inc(Steps);
    end;
    AssertEquals('one undo takes it back', 1, Steps);
    AssertEquals('to what was there', Before,
      StringReplace(UTF8Encode(FEditor.Text), #13, '', [rfReplaceAll]));
  end;
end;

initialization
  RegisterTest(TEditorSurfaceTests);

end.
