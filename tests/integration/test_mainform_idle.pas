unit test_mainform_idle;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry, tyControls.Segmented,
  tyfpcode.core.settings, tyfpcode.mainform, tyfpcode.app.editortabs,
  test_support;

type
  TMainFormIdleTests = class(TTestCase)
  private
    FFlips: TStringList;
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    procedure NoteFlip(Sender: TObject);
    procedure OpenFormUnit;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ADesignTabLeavesTheCodeEditorAloneBetweenPolls;
  end;

implementation

procedure TMainFormIdleTests.SetUp;
begin
  inherited SetUp;
  FFlips := TStringList.Create;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(
    CreateTestDirectory('tyfpcode-idle-'));
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormIdleTests.TearDown;
var
  FailedPath, StateDirectory: string;
  Removed: Boolean;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FreeAndNil(FForm);
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory, GetTickCount64 + TestTreeRemovalDeadlineMs,
      FailedPath);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  Removed := RemoveTestTree(FRoot, GetTickCount64 + 10000, FailedPath);
  FreeAndNil(FFlips);
  inherited TearDown;
  AssertTrue('the idle test tree is removed: ' + FailedPath, Removed);
end;

procedure TMainFormIdleTests.NoteFlip(Sender: TObject);
begin
  FFlips.Add(TControl(Sender).Name + ' ' +
    BoolToStr(TControl(Sender).Visible, 'shown', 'hidden'));
end;

procedure TMainFormIdleTests.OpenFormUnit;
begin
  CopyTestFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.lfm',
    FRoot + 'tyfpcode.mainform.lfm');
  CopyTestFile(RepositoryRoot + 'ide' + PathDelim + 'tyfpcode.mainform.pas',
    FRoot + 'tyfpcode.mainform.pas');
  AssertTrue('the form unit opens',
    FForm.OpenDocument(FRoot + 'tyfpcode.mainform.pas'));
  FForm.Poll;
end;

procedure TMainFormIdleTests.ADesignTabLeavesTheCodeEditorAloneBetweenPolls;
var
  Editor, DesignCanvas: TControl;
begin
  OpenFormUnit;
  (FForm.FindComponent('ModuleSwitch') as TTySegmented).ItemIndex := 1;
  FForm.Poll;
  Editor := FForm.FindComponent('CodeEditor') as TControl;
  DesignCanvas := FForm.FindComponent('DesignCanvas') as TControl;
  AssertTrue('the design canvas shows', DesignCanvas.Visible);
  AssertFalse('the code editor gives way to it', Editor.Visible);
  Editor.AddHandlerOnVisibleChanged(@NoteFlip);
  DesignCanvas.AddHandlerOnVisibleChanged(@NoteFlip);
  try
    FForm.Poll;
    FForm.Poll;
  finally
    Editor.RemoveHandlerOnVisibleChanged(@NoteFlip);
    DesignCanvas.RemoveHandlerOnVisibleChanged(@NoteFlip);
  end;
  AssertEquals('two polls of an open design show and hide nothing', '',
    Trim(FFlips.CommaText));
end;

initialization
  RegisterTest(TMainFormIdleTests);

end.
