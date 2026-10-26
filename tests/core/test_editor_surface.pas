unit test_editor_surface;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, fpcunit, testregistry, ATSynEdit,
  tyfpcode.core.document, tyfpcode.core.textsurface, tyfpcode.ui.editorview, test_support;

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

initialization
  RegisterTest(TEditorSurfaceTests);

end.
