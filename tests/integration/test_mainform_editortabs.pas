unit test_mainform_editortabs;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, LCLType, fpcunit, testregistry,
  tyControls.TabSet, tyfpcode.app.controller, tyfpcode.app.editortabs,
  tyfpcode.lang.protocol, tyfpcode.core.settings, tyfpcode.mainform,
  test_support, test_mainform_support, test_controller;

type
  TMainFormEditorTabsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FDialogs: TFakeAppDialogs;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    function Strip: TTyTabSet;
    function MakeUnit(const AName: string): string;
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure StartClean;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OpeningTwoFilesShowsTwoTabs;
    procedure ClickingATabActivatesItsDocument;
    procedure CancelAtTheSavePromptKeepsTheTab;
    procedure ADefinitionJumpOpensAPreviewThatTypingPromotes;
    procedure CtrlF4ClosesAndCtrlTabMoves;
    procedure CloseOthersKeepsOneTab;
    procedure AnUnsavedTabShowsTheDot;
    procedure TheStripIs35High;
  end;

implementation

procedure TMainFormEditorTabsTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-edtabs-'));
  FForm := TQueuedTerminalMainForm.Create(nil);
  FDialogs := TFakeAppDialogs.Create;
  FForm.SetDialogsForTest(FDialogs);
  StartClean;
end;

procedure TMainFormEditorTabsTests.TearDown;
begin
  FreeAndNil(FForm);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  inherited TearDown;
end;

procedure TMainFormEditorTabsTests.StartClean;
begin
  FDialogs.UnsavedChoice := tucDiscard;
  while FForm.Controller.Documents.Count > 0 do
    AssertTrue('a restored document closes',
      FForm.Controller.CloseDocument(FForm.Controller.Documents.Count - 1));
  FForm.RefreshDocumentStrip;
end;

function TMainFormEditorTabsTests.Strip: TTyTabSet;
begin
  Result := FindOwnedComponent(FForm, 'DocumentTabs') as TTyTabSet;
  AssertNotNull('the document tab strip exists', Result);
end;

function TMainFormEditorTabsTests.MakeUnit(const AName: string): string;
begin
  Result := FRoot + AName;
  WriteTestFile(Result, 'unit ' + ChangeFileExt(AName, '') + ';'#13#10'end.'#13#10);
end;

procedure TMainFormEditorTabsTests.Press(AKey: Word; AShift: TShiftState);
var
  Key: Word;
begin
  Key := AKey;
  FForm.OnKeyDown(FForm, Key, AShift);
  AssertEquals('the shortcut is consumed', 0, Key);
end;

procedure TMainFormEditorTabsTests.OpeningTwoFilesShowsTwoTabs;
begin
  AssertTrue('a opens', FForm.OpenDocument(MakeUnit('a.pas')));
  AssertTrue('b opens', FForm.OpenDocument(MakeUnit('b.pas')));
  AssertEquals('two tabs', 2, Strip.Tabs.Count);
  AssertEquals('named by file', 'a.pas', Strip.Tabs[0]);
  AssertEquals('in order', 'b.pas', Strip.Tabs[1]);
  AssertEquals('the newest is selected', 1, Strip.TabIndex);
end;

procedure TMainFormEditorTabsTests.ClickingATabActivatesItsDocument;
var
  A: string;
begin
  A := MakeUnit('a.pas');
  FForm.OpenDocument(A);
  FForm.OpenDocument(MakeUnit('b.pas'));
  Strip.TabIndex := 0;
  FForm.Poll;
  AssertTrue('a is the active document',
    SameFileName(A, FForm.Controller.Document.Path));
end;

procedure TMainFormEditorTabsTests.CancelAtTheSavePromptKeepsTheTab;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  FForm.Controller.Document.ReplaceText(UnicodeString('unit a;'#13#10'changed'));
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('cancel refuses the close', FForm.CloseTab(0));
  AssertEquals('the tab stays', 1, Strip.Tabs.Count);
  AssertEquals('and so does the document', 1, FForm.Controller.Documents.Count);
  FDialogs.UnsavedChoice := tucDiscard;
end;

procedure TMainFormEditorTabsTests.ADefinitionJumpOpensAPreviewThatTypingPromotes;
var
  There: string;
  Response: TTyLangResponse;
  Index: Integer;
begin
  FForm.OpenDocument(MakeUnit('here.pas'));
  There := MakeUnit('there.pas');
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('There', '', There, 1, 1, 0);
  FForm.Controller.HandleLanguageResponse(nil, lrkDefinition, Response);
  FForm.Poll;
  Index := FForm.EditorTabs.IndexOfPath(There);
  AssertTrue('the jump opened a tab', Index >= 0);
  AssertTrue('as a preview', FForm.EditorTabs[Index].Preview);
  FForm.Controller.Document.ReplaceText(UnicodeString('unit there;'#13#10'typed'));
  FForm.Poll;
  AssertFalse('typing promotes it', FForm.EditorTabs[Index].Preview);
end;

procedure TMainFormEditorTabsTests.CtrlF4ClosesAndCtrlTabMoves;
var
  A: string;
begin
  A := MakeUnit('a.pas');
  FForm.OpenDocument(A);
  FForm.OpenDocument(MakeUnit('b.pas'));
  FForm.OpenDocument(MakeUnit('c.pas'));
  Press(VK_TAB, [ssCtrl]);
  AssertEquals('Ctrl+Tab wraps to the first tab', 0, Strip.TabIndex);
  AssertTrue('and activates it', SameFileName(A, FForm.Controller.Document.Path));
  Press(VK_TAB, [ssCtrl, ssShift]);
  AssertEquals('Ctrl+Shift+Tab goes back to the last', 2, Strip.TabIndex);
  Press(VK_F4, [ssCtrl]);
  AssertEquals('Ctrl+F4 closes it', 2, Strip.Tabs.Count);
end;

procedure TMainFormEditorTabsTests.CloseOthersKeepsOneTab;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  FForm.OpenDocument(MakeUnit('b.pas'));
  FForm.OpenDocument(MakeUnit('c.pas'));
  FForm.CloseOtherTabs(1);
  AssertEquals('one tab remains', 1, Strip.Tabs.Count);
  AssertEquals('the one asked for', 'b.pas', Strip.Tabs[0]);
  AssertNotNull('the strip has a context menu',
    FForm.FindComponent('DocumentTabMenu'));
end;

procedure TMainFormEditorTabsTests.AnUnsavedTabShowsTheDot;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  FForm.Controller.Document.ReplaceText(UnicodeString('unit a;'#13#10'changed'));
  FForm.RefreshDocumentStrip;
  AssertEquals('an unsaved tab starts with a dot',
    UTF8Encode(WideChar($25CF)) + ' a.pas', Strip.Tabs[0]);
end;

procedure TMainFormEditorTabsTests.TheStripIs35High;
begin
  AssertEquals('35 high at 96 DPI', 35, FForm.ScaleFormTo96(Strip.Height));
end;

initialization
  RegisterTest(TMainFormEditorTabsTests);
end.
