unit test_mainform_editortabs;

{$mode objfpc}{$H+}

interface

uses
  Windows, Classes, SysUtils, Controls, Forms, Graphics, LCLType, fpcunit, testregistry,
  tyControls.TabSet, tyControls.TabStrip, tyControls.Types,
  tyfpcode.app.controller, tyfpcode.app.editortabs,
  tyfpcode.app.externalchange, tyfpcode.lang.protocol, tyfpcode.core.settings, tyfpcode.mainform,
  tyfpcode.app.startcenter, tyfpcode.ui.welcomeframe, Menus, ATSynEdit,
  tyControls.Segmented, tyControls.Breadcrumb, tyControls.GlyphButtons,
  tyControls.HtmlLabel, tyControls.Card, tyfpcode.core.capability,
  tyfpcode.ui.theme, tyControls.Base, tyControls.Controller,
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
    FEditorPaints: Integer;
    FLastClickTick: QWord;
    function Strip: TTyTabSet;
    procedure ShowForm;
    procedure MiddleClickTab(AIndex: Integer);
    function MakeUnit(const AName: string): string;
    procedure ShowTwoUnitsAndSettle;
    procedure AssertSwitchingBackPaintsOnce;
    procedure NoteEditorPaint(Sender: TObject; C: TCanvas; const ARect: TRect);
    procedure Press(AKey: Word; AShift: TShiftState);
    procedure StartClean;
    function WelcomeShowing: Boolean;
    procedure DropWelcome;
    function ModuleSwitch: TTySegmented;
    function CopyModule: string;
    function Crumbs: TTyBreadcrumb;
    function OpenWithOutline: string;
    function WelcomeLabel(const AName: string): TTyHtmlLabel;
    procedure JumpTo(const APath: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure OpeningTwoFilesShowsTwoTabs;
    procedure SwitchingTabsPaintsTheEditorOnce;
    procedure SwitchingToAFileWithABreakpointPaintsItOnce;
    procedure ClickingATabActivatesItsDocument;
    procedure CancelAtTheSavePromptKeepsTheTab;
    procedure ADefinitionJumpOpensAPreviewThatTypingPromotes;
    procedure ASecondJumpReplacesThePreview;
    procedure OpeningAPreviewedFilePinsIt;
    procedure APreviewTabIsDrawnAsPreview;
    procedure CtrlF4ClosesAndCtrlTabMoves;
    procedure CloseOthersKeepsOneTab;
    procedure AModifiedTabShowsTheDotNotAMark;
    procedure ATabNamesItsFullPathInItsHint;
    procedure AMiddleClickOnAModifiedTabAsksFirst;
    procedure ATabChangedOnDiskTakesTheWarningInk;
    procedure TheStripIs35High;
    procedure WelcomeOpensWhenNothingElseIs;
    procedure ClosingTheLastTabShowsWelcome;
    procedure ARecentFileOpensFromWelcome;
    procedure ARecentLinkOpensItsFileOnTheNextTick;
    procedure TheOpenFileLinkAsksOnTheNextTick;
    procedure TheToolchainSectionNamesEachCapability;
    procedure WelcomeIsDrawnByHtmlLabels;
    procedure ARecentPathWithAnAmpersandOpens;
    procedure SwitchingTheThemeRecoloursWelcome;
    procedure AForeignLinkDoesNothing;
    procedure ColumnsHoldTheirSectionsAfterAResize;
    procedure WelcomeContainersDrawNoFrame;
    procedure HelpWelcomeReopensTheWelcomeTab;
    procedure FileSettingsOpensTheSettingsFile;
    procedure FileSettingsWritesThePendingLayoutFirst;
    procedure FileSettingsOnAFreshProfileWritesAndOpensTheFile;
    procedure ACenterSettingRowOnAFreshProfileWritesAndOpensTheFile;
    procedure OpeningTheActiveFileFromWelcomeShowsIt;
    procedure NavigatingUnderWelcomeShowsTheFile;
    procedure AUnitWithAFormShowsTheSwitcher;
    procedure APlainUnitHidesTheSwitcher;
    procedure ChoosingLfmShowsTheFormText;
    procedure F12TogglesCodeAndDesign;
    procedure AnLfmEditSurvivesSwitchingBack;
    procedure ClosingTheModulePromptsForAnUnsavedLfm;
    procedure TheBreadcrumbNamesTheFileAndTheSymbol;
    procedure ClickingASymbolCrumbMovesTheCaret;
    procedure SplitEditorShowsTheSecondCodeView;
    procedure WelcomeHasNoEditorToolbar;
    procedure SplitViewsStayHiddenUnderWelcome;
    procedure TheThirdViewDisablesSplitAndSaysWhy;
  end;

implementation

type
  TTyStyleAccess = class(TTyCustomControl);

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

procedure TMainFormEditorTabsTests.NoteEditorPaint(Sender: TObject;
  C: TCanvas; const ARect: TRect);
begin
  Inc(FEditorPaints);
end;

procedure TMainFormEditorTabsTests.ShowTwoUnitsAndSettle;
var
  Deadline: QWord;
  Longer: string;
begin
  AssertTrue('a opens', FForm.OpenDocument(MakeUnit('a.pas')));
  DropWelcome;
  Longer := MakeUnit('b.pas');
  WriteTestFile(Longer, 'unit b;'#13#10#13#10'interface'#13#10#13#10 +
    'implementation'#13#10#13#10'end.'#13#10);
  AssertTrue('b opens', FForm.OpenDocument(Longer));
  ShowForm;
  Deadline := GetTickCount64 + 500;
  while GetTickCount64 < Deadline do
  begin
    FForm.Poll;
    Application.ProcessMessages;
    Sleep(5);
  end;
end;

procedure TMainFormEditorTabsTests.AssertSwitchingBackPaintsOnce;
begin
  (FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit)
    .OnDrawEditorBefore := @NoteEditorPaint;
  FEditorPaints := 0;
  Strip.TabIndex := 0;
  Application.ProcessMessages;
  AssertEquals('the other file shows', 1, FEditorPaints);
  FForm.Poll;
  Application.ProcessMessages;
  AssertEquals('and is not drawn again on the next tick', 1, FEditorPaints);
end;

procedure TMainFormEditorTabsTests.SwitchingTabsPaintsTheEditorOnce;
begin
  ShowTwoUnitsAndSettle;
  AssertSwitchingBackPaintsOnce;
end;

procedure TMainFormEditorTabsTests.SwitchingToAFileWithABreakpointPaintsItOnce;
begin
  ShowTwoUnitsAndSettle;
  FForm.Controller.ToggleBreakpoint(FForm.Controller.Documents[0].Path, 1);
  AssertSwitchingBackPaintsOnce;
  AssertEquals('with its breakpoint in the gutter', 1,
    (FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit)
    .Strings.Bookmarks.Count);
end;

procedure TMainFormEditorTabsTests.OpeningTwoFilesShowsTwoTabs;
begin
  AssertTrue('a opens', FForm.OpenDocument(MakeUnit('a.pas')));
  DropWelcome;
  AssertTrue('b opens', FForm.OpenDocument(MakeUnit('b.pas')));
  AssertEquals('two tabs', 2, Strip.Tabs.Count);
  AssertEquals('named by file', 'a.pas', Strip.Tabs[0]);
  AssertEquals('in order', 'b.pas', Strip.Tabs[1]);
  AssertTrue('a tab may fade in', Strip.AnimationsEnabled);
  AssertEquals('but only where the system animates',
    Ord(tamFollowSystem), Ord(TyDefaultController.AnimationMode));
  AssertEquals('the newest is selected', 1, Strip.TabIndex);
end;

procedure TMainFormEditorTabsTests.ClickingATabActivatesItsDocument;
var
  A: string;
begin
  A := MakeUnit('a.pas');
  FForm.OpenDocument(A);
  DropWelcome;
  FForm.OpenDocument(MakeUnit('b.pas'));
  Strip.TabIndex := 0;
  FForm.Poll;
  AssertTrue('a is the active document',
    SameFileName(A, FForm.Controller.Document.Path));
end;

procedure TMainFormEditorTabsTests.CancelAtTheSavePromptKeepsTheTab;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  DropWelcome;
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

procedure TMainFormEditorTabsTests.JumpTo(const APath: string);
var
  Response: TTyLangResponse;
begin
  Response := Default(TTyLangResponse);
  Response.Outcome := loOk;
  Response.AddItem('Target', '', APath, 1, 1, 0);
  FForm.Controller.HandleLanguageResponse(nil, lrkDefinition, Response);
  FForm.Poll;
end;

procedure TMainFormEditorTabsTests.ASecondJumpReplacesThePreview;
var
  There, Third: string;
begin
  FForm.OpenDocument(MakeUnit('here.pas'));
  There := MakeUnit('there.pas');
  Third := MakeUnit('third.pas');
  JumpTo(There);
  JumpTo(Third);
  FForm.Poll;
  AssertEquals('the first preview has no tab', -1,
    FForm.EditorTabs.IndexOfPath(There));
  AssertEquals('nor an open document', -1,
    FForm.Controller.Documents.IndexOfPath(There));
  AssertTrue('the second jump is the preview',
    FForm.EditorTabs[FForm.EditorTabs.IndexOfPath(Third)].Preview);
  AssertEquals('beside the file the user opened', 2, Strip.Tabs.Count);
end;

procedure TMainFormEditorTabsTests.OpeningAPreviewedFilePinsIt;
var
  There: string;
begin
  FForm.OpenDocument(MakeUnit('here.pas'));
  There := MakeUnit('there.pas');
  JumpTo(There);
  AssertTrue('the jump previews',
    FForm.EditorTabs[FForm.EditorTabs.IndexOfPath(There)].Preview);
  AssertTrue('the user opens it', FForm.OpenDocument(There));
  FForm.Poll;
  AssertFalse('which pins it',
    FForm.EditorTabs[FForm.EditorTabs.IndexOfPath(There)].Preview);
end;

procedure TMainFormEditorTabsTests.APreviewTabIsDrawnAsPreview;
var
  Here, There, Third: string;
  Index: Integer;
begin
  Here := MakeUnit('here.pas');
  FForm.OpenDocument(Here);
  There := MakeUnit('there.pas');
  JumpTo(There);
  Index := FForm.EditorTabs.IndexOfPath(There);
  AssertTrue('the jump opened a preview', FForm.EditorTabs[Index].Preview);
  AssertTrue('which the strip is told to draw as one',
    Strip.TabState(Index).Preview);
  AssertFalse('the tab the user opened is not one',
    Strip.TabState(FForm.EditorTabs.IndexOfPath(Here)).Preview);
  FForm.Controller.Document.ReplaceText(UnicodeString('unit there;'#13#10'typed'));
  FForm.Poll;
  AssertFalse('typing in it draws it as an ordinary tab',
    Strip.TabState(Index).Preview);
  Third := MakeUnit('third.pas');
  JumpTo(Third);
  Index := FForm.EditorTabs.IndexOfPath(Third);
  AssertTrue('the next jump is drawn as a preview',
    Strip.TabState(Index).Preview);
  AssertTrue('the user opens it', FForm.OpenDocument(Third));
  FForm.Poll;
  AssertFalse('which draws it as an ordinary tab',
    Strip.TabState(FForm.EditorTabs.IndexOfPath(Third)).Preview);
end;

procedure TMainFormEditorTabsTests.CtrlF4ClosesAndCtrlTabMoves;
var
  A: string;
begin
  A := MakeUnit('a.pas');
  FForm.OpenDocument(A);
  DropWelcome;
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
  DropWelcome;
  FForm.OpenDocument(MakeUnit('b.pas'));
  FForm.OpenDocument(MakeUnit('c.pas'));
  FForm.CloseOtherTabs(1);
  AssertEquals('one tab remains', 1, Strip.Tabs.Count);
  AssertEquals('the one asked for', 'b.pas', Strip.Tabs[0]);
  AssertNotNull('the strip has a context menu',
    FForm.FindComponent('DocumentTabMenu'));
end;

procedure TMainFormEditorTabsTests.ShowForm;
begin
  FForm.SetBounds(0, 0, 1280, 800);
  FForm.Show;
  FForm.Poll;
  Application.ProcessMessages;
  FForm.Poll;
end;

procedure TMainFormEditorTabsTests.MiddleClickTab(AIndex: Integer);
var
  Since: QWord;
  Tab: TRect;
  Where: LPARAM;
begin
  Tab := Strip.TabRect(AIndex);
  AssertFalse('the tab has a place on the strip', IsRectEmpty(Tab));
  Since := GetTickCount64 - FLastClickTick;
  if Since <= 2 * GetDoubleClickTime then
    Sleep(2 * GetDoubleClickTime - Since);
  Where := LPARAM((((Tab.Top + Tab.Bottom) div 2) shl 16) or
    (((Tab.Left + Tab.Right) div 2) and $FFFF));
  Windows.SendMessage(Strip.Handle, WM_MBUTTONDOWN, MK_MBUTTON, Where);
  Windows.SendMessage(Strip.Handle, WM_MBUTTONUP, 0, Where);
  FLastClickTick := GetTickCount64;
end;

procedure TMainFormEditorTabsTests.AModifiedTabShowsTheDotNotAMark;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  DropWelcome;
  FForm.Controller.Document.ReplaceText(UnicodeString('unit a;'#13#10'changed'));
  FForm.RefreshDocumentStrip;
  AssertEquals('the caption is the file name alone', 'a.pas', Strip.Tabs[0]);
  AssertTrue('the strip knows the tab is modified', Strip.TabState(0).Modified);
  AssertEquals('so its slot shows the dot', Ord(tsmModified),
    Ord(Strip.TabSlotMark(0)));
end;

procedure TMainFormEditorTabsTests.ATabNamesItsFullPathInItsHint;
var
  Path: string;
begin
  Path := MakeUnit('a.pas');
  FForm.OpenDocument(Path);
  DropWelcome;
  AssertEquals('the hint is the full path', Path, Strip.TabState(0).Hint);
  AssertTrue('and the strip shows hints', Strip.ShowHint);
end;

procedure TMainFormEditorTabsTests.AMiddleClickOnAModifiedTabAsksFirst;
var
  Prompts: Integer;
begin
  ShowForm;
  FForm.OpenDocument(MakeUnit('a.pas'));
  DropWelcome;
  FForm.OpenDocument(MakeUnit('b.pas'));
  FForm.Controller.Document.ReplaceText(UnicodeString('unit b;'#13#10'changed'));
  FForm.RefreshDocumentStrip;
  Application.ProcessMessages;
  Prompts := FDialogs.UnsavedPrompts;
  FDialogs.UnsavedChoice := tucCancel;
  MiddleClickTab(1);
  AssertEquals('a middle click asks before it discards', Prompts + 1,
    FDialogs.UnsavedPrompts);
  AssertEquals('about the modified file', 'b.pas',
    ExtractFileName(FDialogs.UnsavedPath));
  AssertEquals('and cancel keeps the tab', 2, Strip.Tabs.Count);
  FDialogs.UnsavedChoice := tucDiscard;
  MiddleClickTab(1);
  AssertEquals('discarding lets it close', 1, Strip.Tabs.Count);
  AssertEquals('beside the other tab', 'a.pas', Strip.Tabs[0]);
end;

procedure TMainFormEditorTabsTests.ATabChangedOnDiskTakesTheWarningInk;
var
  First: string;
begin
  First := MakeUnit('first.pas');
  FForm.OpenDocument(First);
  DropWelcome;
  FForm.OpenDocument(MakeUnit('second.pas'));
  FForm.Poll;
  AssertEquals('an untouched tab takes the theme''s ink', 0,
    TyAlphaOf(Strip.TabState(0).TextColor));
  Strip.TabIndex := 0;
  FForm.Poll;
  WriteTestFile(First, 'unit first;'#13#10'{ new }'#13#10'end.'#13#10);
  FForm.Poll;
  AssertEquals('the changed tab takes the warning ink',
    ThemeTokenColor('--warning'), TyColorToLCL(Strip.TabState(0).TextColor));
  AssertEquals('the other keeps the theme''s', 0,
    TyAlphaOf(Strip.TabState(1).TextColor));
  Strip.TabIndex := 1;
  FForm.Poll;
  AssertEquals('behind another tab it keeps the warning ink',
    ThemeTokenColor('--warning'), TyColorToLCL(Strip.TabState(0).TextColor));
  Strip.TabIndex := 0;
  FForm.Poll;
  FForm.Controller.KeepActiveDocument;
  FForm.Poll;
  AssertEquals('keeping the file gives the theme''s ink back', 0,
    TyAlphaOf(Strip.TabState(0).TextColor));
end;

procedure TMainFormEditorTabsTests.TheStripIs35High;
begin
  AssertEquals('35 high at 96 DPI', 35, FForm.ScaleFormTo96(Strip.Height));
end;

procedure TMainFormEditorTabsTests.DropWelcome;
begin
  if FForm.EditorTabs.IndexOfKind(etkWelcome) >= 0 then
    AssertTrue('Welcome closes beside an open file',
      FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkWelcome)));
end;

function TMainFormEditorTabsTests.WelcomeShowing: Boolean;
begin
  Result := FForm.WelcomeFrame.Visible and
    not (FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit).Visible;
end;

procedure TMainFormEditorTabsTests.WelcomeOpensWhenNothingElseIs;
begin
  AssertTrue('with nothing open, Welcome shows instead of an editor',
    WelcomeShowing);
  AssertEquals('as a tab of its own', 'Welcome', Strip.Tabs[Strip.TabIndex]);
end;

procedure TMainFormEditorTabsTests.ClosingTheLastTabShowsWelcome;
var
  Index: Integer;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  AssertFalse('a file hides Welcome', WelcomeShowing);
  Index := FForm.EditorTabs.IndexOfPath(FRoot + 'a.pas');
  FForm.CloseOtherTabs(Index);
  AssertEquals('only the file is left', 1, Strip.Tabs.Count);
  AssertTrue('the file closes', FForm.CloseTab(0));
  AssertTrue('closing the last tab shows Welcome', WelcomeShowing);
end;

procedure TMainFormEditorTabsTests.ARecentFileOpensFromWelcome;
var
  A: string;
begin
  A := MakeUnit('a.pas');
  FForm.OpenDocument(A);
  AssertTrue('a closes', FForm.CloseTab(FForm.EditorTabs.IndexOfPath(A)));
  AssertTrue('Welcome lists a recent file', FForm.WelcomeFrame.RecentCount > 0);
  FForm.WelcomeFrame.OpenRecentForTest(0);
  FForm.Poll;
  AssertTrue('the most recent file opens again',
    FForm.EditorTabs.IndexOfPath(A) >= 0);
  AssertFalse('and takes Welcome''s place', WelcomeShowing);
end;

procedure TMainFormEditorTabsTests.ARecentLinkOpensItsFileOnTheNextTick;
var
  A, B: string;
  Links: Integer;
begin
  A := MakeUnit('a.pas');
  B := MakeUnit('b.pas');
  FForm.OpenDocument(A);
  FForm.OpenDocument(B);
  StartClean;
  AssertTrue('Welcome shows', WelcomeShowing);
  Links := FForm.WelcomeFrame.RecentCount;
  AssertTrue('both files are recent', Links >= 2);
  FForm.WelcomeFrame.OpenRecentForTest(1);
  AssertEquals('nothing opens inside the link''s own click', -1,
    FForm.EditorTabs.IndexOfPath(A));
  AssertEquals('so the links are not rebuilt under it', Links,
    FForm.WelcomeFrame.RecentCount);
  FForm.Poll;
  AssertTrue('the poll tick opens the older file',
    FForm.EditorTabs.IndexOfPath(A) >= 0);
  AssertFalse('in Welcome''s place', WelcomeShowing);
end;

procedure TMainFormEditorTabsTests.TheOpenFileLinkAsksOnTheNextTick;
var
  A: string;
begin
  A := MakeUnit('a.pas');
  FDialogs.AcceptOpenPath(A);
  FForm.WelcomeFrame.ClickLinkForTest('tyfpcode:open-file');
  AssertEquals('the link''s own click asks nothing', 0, FDialogs.OpenPrompts);
  AssertTrue('and Welcome stays', WelcomeShowing);
  FForm.Poll;
  AssertEquals('the poll tick asks for the file', 1, FDialogs.OpenPrompts);
  AssertTrue('and opens it', FForm.EditorTabs.IndexOfPath(A) >= 0);
end;

function TMainFormEditorTabsTests.WelcomeLabel(const AName: string): TTyHtmlLabel;
begin
  Result := FForm.WelcomeFrame.FindComponent(AName) as TTyHtmlLabel;
  AssertNotNull(AName + ' exists', Result);
end;

procedure TMainFormEditorTabsTests.TheToolchainSectionNamesEachCapability;
var
  Capability: TTyCapabilityId;
begin
  FForm.Poll;
  for Capability := Low(TTyCapabilityId) to High(TTyCapabilityId) do
    AssertTrue('the toolchain section names ' + CapabilityDisplayName(Capability),
      Pos(CapabilityDisplayName(Capability),
      WelcomeLabel('ToolchainLabel').Html) > 0);
end;

procedure TMainFormEditorTabsTests.WelcomeIsDrawnByHtmlLabels;
const
  Names: array[0..4] of string = ('HeaderLabel', 'StartLabel', 'RecentLabel',
    'ToolchainLabel', 'ShortcutsLabel');
var
  Index: Integer;
begin
  for Index := 0 to High(Names) do
    AssertTrue(Names[Index] + ' is an HTML label',
      FForm.WelcomeFrame.FindComponent(Names[Index]) is TTyHtmlLabel);
  for Index := 0 to FForm.WelcomeFrame.ComponentCount - 1 do
    AssertFalse('Welcome has no cards',
      FForm.WelcomeFrame.Components[Index] is TTyCard);
end;

procedure TMainFormEditorTabsTests.ARecentPathWithAnAmpersandOpens;
var
  Folder, Path: string;
begin
  Folder := FRoot + 'a&b' + PathDelim;
  AssertTrue('the folder exists', ForceDirectories(Folder));
  Path := Folder + 'amp.pas';
  WriteTestFile(Path, 'unit amp;'#13#10'end.'#13#10);
  AssertTrue('the file opens', FForm.OpenDocument(Path));
  StartClean;
  FForm.Poll;
  AssertTrue('Welcome shows the folder escaped',
    Pos('a&amp;b', WelcomeLabel('RecentLabel').Html) > 0);
  FForm.WelcomeFrame.ClickLinkForTest('tyfpcode:recent:0');
  AssertEquals('nothing opens inside the click', -1,
    FForm.EditorTabs.IndexOfPath(Path));
  FForm.Poll;
  AssertTrue('the poll tick opens that exact file',
    FForm.EditorTabs.IndexOfPath(Path) >= 0);
end;

procedure TMainFormEditorTabsTests.SwitchingTheThemeRecoloursWelcome;
begin
  try
    FForm.SelectTheme(ptDark);
    FForm.Poll;
    AssertTrue('the dark ready colour',
      Pos('#89D185', WelcomeLabel('ToolchainLabel').Html) > 0);
    FForm.SelectTheme(ptLight);
    AssertTrue('the light ready colour at once',
      Pos('#388A34', WelcomeLabel('ToolchainLabel').Html) > 0);
  finally
    FForm.SelectTheme(ptDark);
  end;
end;

procedure TMainFormEditorTabsTests.ColumnsHoldTheirSectionsAfterAResize;
var
  Right: TControl;
  Toolchain: TTyHtmlLabel;
begin
  FForm.Poll;
  Right := FForm.WelcomeFrame.FindComponent('RightColumn') as TControl;
  Toolchain := WelcomeLabel('ToolchainLabel');
  Toolchain.Height := Right.Height + 200;
  AssertTrue('a section tells the page when its bounds change',
    Assigned(Toolchain.OnChangeBounds));
  Toolchain.OnChangeBounds(Toolchain);
  AssertTrue('a section that grows when it re-wraps grows its column: ' +
    IntToStr(Right.Height) + ' < ' + IntToStr(Toolchain.Height +
    WelcomeLabel('ShortcutsLabel').Height),
    Right.Height >= Toolchain.Height + WelcomeLabel('ShortcutsLabel').Height);
end;

procedure TMainFormEditorTabsTests.WelcomeContainersDrawNoFrame;
const
  Names: array[0..3] of string = ('WelcomeBody', 'ContentPanel', 'LeftColumn',
    'RightColumn');
var
  Index: Integer;
  Container: TTyCustomControl;
begin
  for Index := 0 to High(Names) do
  begin
    Container := FForm.WelcomeFrame.FindComponent(Names[Index]) as TTyCustomControl;
    AssertNotNull(Names[Index] + ' exists', Container);
    AssertEquals(Names[Index] + ' draws no frame', 0,
      TTyStyleAccess(Container).CurrentStyle.BorderWidth);
    AssertEquals(Names[Index] + ' adds no padding', 0,
      TTyStyleAccess(Container).CurrentStyle.Padding.Left);
  end;
end;

procedure TMainFormEditorTabsTests.AForeignLinkDoesNothing;
var
  Count: Integer;
begin
  Count := FForm.Controller.Documents.Count;
  FForm.WelcomeFrame.ClickLinkForTest('http://example.com');
  FForm.Poll;
  AssertEquals('a link that is not ours opens nothing', Count,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormEditorTabsTests.HelpWelcomeReopensTheWelcomeTab;
var
  Menu: TMainMenu;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkWelcome));
  AssertEquals('Welcome is gone', -1, FForm.EditorTabs.IndexOfKind(etkWelcome));
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Menu.Items.Find('&Help').Find('Welcome').Click;
  AssertTrue('Help > Welcome brings it back', WelcomeShowing);
  AssertNull('Welcome has left the View menu',
    Menu.Items.Find('&View').Find('Welcome'));
end;

procedure TMainFormEditorTabsTests.FileSettingsOpensTheSettingsFile;
var
  Menu: TMainMenu;
  Index: Integer;
begin
  FForm.Settings.Save;
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Menu.Items.Find('&Tools').Find('Settings').Click;
  FForm.Poll;
  Index := FForm.EditorTabs.IndexOfPath(FForm.Settings.Path);
  AssertTrue('File > Settings opens the settings file as a tab', Index >= 0);
  AssertTrue('as a Code tab', FForm.EditorTabs[Index].Kind = etkCode);
  AssertEquals('and shows it', Index, FForm.EditorTabs.Active);
  AssertFalse('so Welcome is not over it', WelcomeShowing);
end;

procedure TMainFormEditorTabsTests.FileSettingsWritesThePendingLayoutFirst;
var
  Deadline: QWord;
  Menu: TMainMenu;
begin
  FForm.Settings.Save;
  FForm.ToggleSideBar;
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Menu.Items.Find('&Tools').Find('Settings').Click;
  Deadline := GetTickCount64 + 1500;
  while GetTickCount64 < Deadline do
  begin
    FForm.Poll;
    Application.ProcessMessages;
    Sleep(20);
  end;
  AssertEquals('the settings are shown', FForm.Settings.Path,
    FForm.Controller.Document.Path);
  AssertTrue('and the workbench does not take its own late write for a change '
    + 'on disk', FForm.Controller.ActiveExternalChange.Kind = eckNone);
end;

procedure TMainFormEditorTabsTests.FileSettingsOnAFreshProfileWritesAndOpensTheFile;
var
  Menu: TMainMenu;
  Index: Integer;
begin
  try
    if FileExists(FForm.Settings.Path) then
      AssertTrue('the real settings file is removed for the test',
        SysUtils.DeleteFile(FForm.Settings.Path));
    Menu := FForm.FindComponent('MainMenu') as TMainMenu;
    Menu.Items.Find('&Tools').Find('Settings').Click;
    FForm.Poll;
    AssertTrue('File > Settings writes the missing settings file',
      FileExists(FForm.Settings.Path));
    Index := FForm.EditorTabs.IndexOfPath(FForm.Settings.Path);
    AssertTrue('and opens it as a tab', Index >= 0);
    AssertTrue('as a Code tab', FForm.EditorTabs[Index].Kind = etkCode);
    AssertEquals('and shows it', Index, FForm.EditorTabs.Active);
  finally
    if FSettingsExisted then
      WriteTestFile(FSettingsPath, FSettingsSnapshot)
    else if FileExists(FSettingsPath) then
      SysUtils.DeleteFile(FSettingsPath);
  end;
end;

procedure TMainFormEditorTabsTests.
  ACenterSettingRowOnAFreshProfileWritesAndOpensTheFile;
var
  Index: Integer;
begin
  try
    if FileExists(FForm.Settings.Path) then
      AssertTrue('the real settings file is removed for the test',
        SysUtils.DeleteFile(FForm.Settings.Path));
    FDialogs.Messages.Clear;
    FForm.FilterCommandCenter(UserSettingsLayoutBottomPageKey);
    FForm.InvokeQuickPickItemForTest('setting:' +
      UserSettingsLayoutBottomPageKey);
    FForm.Poll;
    AssertEquals('the settings row raises no dialog: ' +
      FDialogs.Messages.Text, 0, FDialogs.Messages.Count);
    AssertTrue('the settings row writes the missing settings file',
      FileExists(FForm.Settings.Path));
    Index := FForm.EditorTabs.IndexOfPath(FForm.Settings.Path);
    AssertTrue('and opens it as a tab', Index >= 0);
    AssertTrue('as a Code tab', FForm.EditorTabs[Index].Kind = etkCode);
    AssertEquals('and shows it', Index, FForm.EditorTabs.Active);
  finally
    if FSettingsExisted then
      WriteTestFile(FSettingsPath, FSettingsSnapshot)
    else if FileExists(FSettingsPath) then
      SysUtils.DeleteFile(FSettingsPath);
  end;
end;

procedure TMainFormEditorTabsTests.OpeningTheActiveFileFromWelcomeShowsIt;
var
  A: string;
  Menu: TMainMenu;
begin
  A := MakeUnit('a.pas');
  FForm.OpenDocument(A);
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Menu.Items.Find('&Help').Find('Welcome').Click;
  FForm.Poll;
  AssertTrue('Welcome stays over the open file across a poll', WelcomeShowing);
  AssertTrue('the file opens again', FForm.OpenDocument(A));
  FForm.Poll;
  AssertFalse('opening the file that is already active shows it',
    WelcomeShowing);
end;

procedure TMainFormEditorTabsTests.NavigatingUnderWelcomeShowsTheFile;
var
  Menu: TMainMenu;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Menu.Items.Find('&Help').Find('Welcome').Click;
  FForm.Poll;
  AssertTrue('Welcome shows', WelcomeShowing);
  AssertTrue('a navigation lands in the file', FForm.Controller.NavigateTo(1, 1));
  FForm.Poll;
  AssertFalse('and shows it', WelcomeShowing);
end;

function TMainFormEditorTabsTests.ModuleSwitch: TTySegmented;
begin
  Result := FindOwnedComponent(FForm, 'ModuleSwitch') as TTySegmented;
  AssertNotNull('the module switch exists', Result);
end;

function TMainFormEditorTabsTests.CopyModule: string;
begin
  CopyTestFile(LpiFixturePath('module_demo.pas'), FRoot + 'module_demo.pas');
  CopyTestFile(LpiFixturePath('module_demo.lfm'), FRoot + 'module_demo.lfm');
  Result := FRoot + 'module_demo.pas';
end;

procedure TMainFormEditorTabsTests.AUnitWithAFormShowsTheSwitcher;
begin
  AssertTrue('the unit opens', FForm.OpenDocument(CopyModule));
  AssertTrue('a unit with a form shows the switch', ModuleSwitch.Visible);
  AssertEquals('it offers code first', 'Code', ModuleSwitch.Items[0]);
  AssertEquals('then the design', 'Design', ModuleSwitch.Items[1]);
  AssertEquals('then the form text', 'LFM', ModuleSwitch.Items[2]);
  AssertEquals('and starts on code', 0, ModuleSwitch.ItemIndex);
  AssertEquals('the module is one tab', 1, Strip.Tabs.Count);
end;

procedure TMainFormEditorTabsTests.APlainUnitHidesTheSwitcher;
begin
  FForm.OpenDocument(MakeUnit('plain.pas'));
  AssertFalse('a unit without a form hides the switch', ModuleSwitch.Visible);
end;

procedure TMainFormEditorTabsTests.ChoosingLfmShowsTheFormText;
begin
  FForm.OpenDocument(CopyModule);
  ModuleSwitch.ItemIndex := 2;
  AssertTrue('the form text is the active document',
    SameFileName(FRoot + 'module_demo.lfm', FForm.Controller.Document.Path));
  AssertTrue('and the editor shows it', Pos('object ModuleDemoForm',
    (FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit).Text) > 0);
  AssertEquals('still one tab', 1, Strip.Tabs.Count);
end;

procedure TMainFormEditorTabsTests.F12TogglesCodeAndDesign;
begin
  FForm.OpenDocument(CopyModule);
  Press(VK_F12, []);
  AssertEquals('F12 shows the design, as in Lazarus', 1,
    ModuleSwitch.ItemIndex);
  AssertTrue('of the unit, not its form text',
    SameFileName(FRoot + 'module_demo.pas', FForm.Controller.Document.Path));
  Press(VK_F12, []);
  AssertEquals('F12 again shows the code', 0, ModuleSwitch.ItemIndex);
end;

procedure TMainFormEditorTabsTests.AnLfmEditSurvivesSwitchingBack;
begin
  FForm.OpenDocument(CopyModule);
  ModuleSwitch.ItemIndex := 2;
  FForm.Controller.Document.ReplaceText(UnicodeString('object Edited: TForm'#13#10'end'#13#10));
  ModuleSwitch.ItemIndex := 0;
  ModuleSwitch.ItemIndex := 2;
  AssertTrue('the form edit is still there',
    Pos('Edited', UTF8Encode(FForm.Controller.Document.Text)) > 0);
  AssertEquals('and the module tab keeps its caption', 'module_demo.pas',
    Strip.Tabs[0]);
  AssertEquals('while its dot shows it is unsaved', Ord(tsmModified),
    Ord(Strip.TabSlotMark(0)));
end;

procedure TMainFormEditorTabsTests.ClosingTheModulePromptsForAnUnsavedLfm;
begin
  FForm.OpenDocument(CopyModule);
  ModuleSwitch.ItemIndex := 2;
  FForm.Controller.Document.ReplaceText(UnicodeString('object Edited: TForm'#13#10'end'#13#10));
  FDialogs.UnsavedChoice := tucCancel;
  AssertFalse('cancel at the form''s prompt keeps the module', FForm.CloseTab(0));
  AssertEquals('the tab stays', 1, Strip.Tabs.Count);
  FDialogs.UnsavedChoice := tucDiscard;
end;

function TMainFormEditorTabsTests.Crumbs: TTyBreadcrumb;
begin
  Result := FindOwnedComponent(FForm, 'CodeBreadcrumb') as TTyBreadcrumb;
  AssertNotNull('the breadcrumb exists', Result);
end;

function TMainFormEditorTabsTests.OpenWithOutline: string;
var
  Items: TTyLangItems;
  Text: string;
  Line: Integer;
begin
  Text := '';
  for Line := 1 to 30 do
    Text := Text + 'line' + IntToStr(Line) + #13#10;
  Result := FRoot + 'outlined.pas';
  WriteTestFile(Result, Text);
  AssertTrue('the unit opens', FForm.OpenDocument(Result));
  Items := nil;
  SetLength(Items, 2);
  Items[0] := Default(TTyLangItem);
  Items[0].Text := 'TMainForm';
  Items[0].Line := 5;
  Items[0].Column := 1;
  Items[1] := Default(TTyLangItem);
  Items[1].Text := 'Poll';
  Items[1].Line := 10;
  Items[1].Column := 3;
  Items[1].Depth := 1;
  FForm.Controller.SetOutlineForTest(FForm.Controller.Document.Path,
    FForm.Controller.Document.Version, Items);
end;

procedure TMainFormEditorTabsTests.TheBreadcrumbNamesTheFileAndTheSymbol;
var
  Editor: TATSynEdit;
begin
  OpenWithOutline;
  Editor := FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit;
  Editor.DoCaretSingle(0, 14);
  FForm.Poll;
  AssertEquals('folder, file, class and method', 4, Crumbs.Items.Count);
  AssertEquals('the file', 'outlined.pas', Crumbs.Items[1]);
  AssertEquals('the class', 'TMainForm', Crumbs.Items[2]);
  AssertEquals('the method', 'Poll', Crumbs.Items[3]);
end;

procedure TMainFormEditorTabsTests.ClickingASymbolCrumbMovesTheCaret;
var
  Editor: TATSynEdit;
begin
  OpenWithOutline;
  Editor := FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit;
  Editor.DoCaretSingle(0, 14);
  FForm.Poll;
  Crumbs.OnCrumbClick(Crumbs, 2);
  AssertEquals('the caret moves to the class line', 4, Editor.Carets[0].PosY);
end;

procedure TMainFormEditorTabsTests.SplitEditorShowsTheSecondCodeView;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  AssertEquals('one code view', 1, FForm.VisibleEditorCountForTest);
  (FindOwnedComponent(FForm, 'SplitEditorButton') as TTySpeedButton).Click;
  FForm.Poll;
  AssertEquals('the split shows a second view', 2, FForm.VisibleEditorCountForTest);
end;

procedure TMainFormEditorTabsTests.WelcomeHasNoEditorToolbar;
begin
  AssertTrue('Welcome shows', WelcomeShowing);
  AssertFalse('the breadcrumb row is hidden on Welcome',
    (FindOwnedComponent(FForm, 'EditorToolbar') as TControl).Visible);
end;

procedure TMainFormEditorTabsTests.SplitViewsStayHiddenUnderWelcome;
var
  Split: TTySpeedButton;
  Menu: TMainMenu;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  Split := FindOwnedComponent(FForm, 'SplitEditorButton') as TTySpeedButton;
  Split.Click;
  FForm.Poll;
  AssertEquals('the split shows two views', 2, FForm.VisibleEditorCountForTest);
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Menu.Items.Find('&Help').Find('Welcome').Click;
  FForm.Poll;
  AssertTrue('Welcome shows', WelcomeShowing);
  Split.Click;
  AssertEquals('refreshing the views under Welcome shows none of them', 0,
    FForm.VisibleEditorCountForTest);
end;

procedure TMainFormEditorTabsTests.TheThirdViewDisablesSplitAndSaysWhy;
var
  Split: TTySpeedButton;
begin
  FForm.OpenDocument(MakeUnit('a.pas'));
  Split := FindOwnedComponent(FForm, 'SplitEditorButton') as TTySpeedButton;
  Split.Click;
  FForm.Poll;
  AssertTrue('a second view leaves room for a third', Split.Enabled);
  Split.Click;
  FForm.Poll;
  AssertEquals('three views', 3, FForm.VisibleEditorCountForTest);
  AssertFalse('the third view disables the split', Split.Enabled);
  AssertEquals('and the hint says why', SplitEditorLimitHint, Split.Hint);
end;

initialization
  RegisterTest(TMainFormEditorTabsTests);
end.
