unit test_mainform_tabkinds;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Menus, fpcunit, testregistry,
  tyControls.TabSet, tyControls.ToolWindows, ATSynEdit,
  tyfpcode.app.editortabs, tyfpcode.core.settings, tyfpcode.mainform,
  tyfpcode.ui.tabbody,
  test_support, test_mainform_support;

type
  TMainFormTabKindsTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsPath: string;
    FSettingsExisted: Boolean;
    FSettingsSnapshot: RawByteString;
    function Strip: TTyTabSet;
    function ExplorerFrame: TControl;
    function ExplorerMemo: TControl;
    function MakeUnit(const AName: string): string;
    function CodeEditorShowing: Boolean;
    procedure ChooseViewMenu(const ACaption: string);
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure ApiExplorerOpensAsATab;
    procedure ApiExplorerReopensTheSameTab;
    procedure TheExplorerLayoutRowOpensTheTab;
    procedure LeavingTheExplorerTabHidesItsBody;
    procedure ClosingTheExplorerTabHidesItsBody;
    procedure HelpAndFpdocHaveNoWindow;
    procedure ALayoutNamingARemovedWindowStillLoads;
    procedure ATextTabWithoutABodyIsRefused;
  end;

implementation

procedure TMainFormTabKindsTests.SetUp;
begin
  inherited SetUp;
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
  FRoot := IncludeTrailingPathDelimiter(CreateTestDirectory('tyfpcode-tabkinds-'));
  FForm := TQueuedTerminalMainForm.Create(nil);
  while FForm.Controller.Documents.Count > 0 do
    FForm.Controller.CloseDocument(FForm.Controller.Documents.Count - 1);
  FForm.RefreshDocumentStrip;
end;

procedure TMainFormTabKindsTests.TearDown;
begin
  FreeAndNil(FForm);
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
  inherited TearDown;
end;

function TMainFormTabKindsTests.Strip: TTyTabSet;
begin
  Result := FindOwnedComponent(FForm, 'DocumentTabs') as TTyTabSet;
  AssertNotNull('the document tab strip exists', Result);
end;

function TMainFormTabKindsTests.ExplorerFrame: TControl;
begin
  Result := FindOwnedComponent(FForm, 'ApiExplorerFrame') as TControl;
  AssertNotNull('the API Explorer frame exists', Result);
end;

function TMainFormTabKindsTests.ExplorerMemo: TControl;
begin
  Result := FindOwnedComponent(FForm, 'ExplorerMemo') as TControl;
  AssertNotNull('the explorer memo exists', Result);
end;

function TMainFormTabKindsTests.MakeUnit(const AName: string): string;
begin
  Result := FRoot + AName;
  WriteTestFile(Result, 'unit ' + ChangeFileExt(AName, '') + ';'#13#10'end.'#13#10);
end;

function TMainFormTabKindsTests.CodeEditorShowing: Boolean;
begin
  Result := (FindOwnedComponent(FForm, 'CodeEditor') as TATSynEdit).Visible;
end;

procedure TMainFormTabKindsTests.ChooseViewMenu(const ACaption: string);
var
  Item: TMenuItem;
  Menu: TMainMenu;
begin
  Menu := FForm.FindComponent('MainMenu') as TMainMenu;
  Item := Menu.Items.Find('&View').Find(ACaption);
  AssertNotNull('View has an item called ' + ACaption, Item);
  Item.Click;
  FForm.Poll;
end;

procedure TMainFormTabKindsTests.ApiExplorerOpensAsATab;
var
  Active: TTyEditorTab;
begin
  ChooseViewMenu('API Explorer');
  AssertTrue('a tab is active', FForm.EditorTabs.Active >= 0);
  Active := FForm.EditorTabs[FForm.EditorTabs.Active];
  AssertTrue('it is a text tab', Active.Kind = etkText);
  AssertEquals('it is the explorer', 'api-explorer', Active.Id);
  AssertEquals('the strip names it', 'API Explorer',
    Strip.Tabs[Strip.TabIndex]);
  AssertTrue('the explorer memo sits in the editor area',
    LivesInside(ExplorerMemo, FindOwnedComponent(FForm, 'EditorHost')));
  AssertFalse('and not in the bottom bar',
    LivesInside(ExplorerMemo, FindOwnedComponent(FForm, 'BottomBar')));
  AssertTrue('the explorer is showing', ExplorerFrame.Visible);
  AssertFalse('the code editor gives way', CodeEditorShowing);
end;

procedure TMainFormTabKindsTests.ApiExplorerReopensTheSameTab;
var
  Count: Integer;
begin
  ChooseViewMenu('API Explorer');
  FForm.OpenDocument(MakeUnit('a.pas'));
  AssertTrue('the file took over',
    FForm.EditorTabs.Active <> FForm.EditorTabs.IndexOfKind(etkText));
  Count := FForm.EditorTabs.Count;
  ChooseViewMenu('API Explorer');
  AssertEquals('no second explorer tab opens', Count, FForm.EditorTabs.Count);
  AssertTrue('the explorer is active again',
    FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkText);
end;

procedure TMainFormTabKindsTests.TheExplorerLayoutRowOpensTheTab;
begin
  FForm.FilterCommandCenter('explorer');
  FForm.InvokeQuickPickItemForTest('api-explorer');
  FForm.Poll;
  AssertTrue('the layout row opened a text tab',
    FForm.EditorTabs[FForm.EditorTabs.Active].Kind = etkText);
  AssertEquals('the panel stayed where it was', 'output',
    FForm.ShelfPageForTest);
  AssertFalse('the overlay dismisses', FForm.QuickPickShowing);
end;

procedure TMainFormTabKindsTests.LeavingTheExplorerTabHidesItsBody;
begin
  ChooseViewMenu('API Explorer');
  FForm.OpenDocument(MakeUnit('a.pas'));
  FForm.Poll;
  AssertFalse('the explorer is hidden under a file', ExplorerFrame.Visible);
  AssertTrue('the code editor is back', CodeEditorShowing);
end;

procedure TMainFormTabKindsTests.ClosingTheExplorerTabHidesItsBody;
begin
  ChooseViewMenu('API Explorer');
  FForm.OpenDocument(MakeUnit('a.pas'));
  FForm.CloseTab(FForm.EditorTabs.IndexOfKind(etkText));
  AssertEquals('the explorer tab is gone', -1,
    FForm.EditorTabs.IndexOfKind(etkText));
  AssertFalse('its body is hidden', ExplorerFrame.Visible);
end;

procedure TMainFormTabKindsTests.HelpAndFpdocHaveNoWindow;
var
  Name: string;
begin
  for Name in ['HelpWin', 'FpdocWin', 'ExplorerWin', 'HelpMemo',
    'FpdocMemo'] do
    AssertNull(Name + ' is gone', FindOwnedComponent(FForm, Name));
  FForm.FilterCommandCenter('fpdoc');
  AssertEquals('no fpdoc layout row', 0,
    Length(FForm.QuickPickTitlesForTest));
  FForm.FilterCommandCenter('help');
  AssertEquals('no help layout row', 0,
    Length(FForm.QuickPickTitlesForTest));
end;

procedure TMainFormTabKindsTests.ALayoutNamingARemovedWindowStillLoads;
const
  OldToolLayout = 'TYTOOLLAYOUT/1|left=240,0|leftWins=FilesWin,OutlineWin,' +
    'ProjectWin,SearchWin,SourceControlWin|leftActive=SourceControlWin|' +
    'right=280,0|rightWins=|rightActive=|bottom=200,0|bottomWins=OutputWin,' +
    'ProblemsWin,TerminalWin,TasksWin,TemplateWin,MergeWin,DeployWin,' +
    'HelpWin,ExplorerWin,FpdocWin|bottomActive=HelpWin|end';
var
  Page: string;
  Saved: TTyUserSettings;
  Bar: TTyToolWindowBar;
begin
  FreeAndNil(FForm);
  for Page in ['help', 'fpdoc', 'explorer'] do
  begin
    Saved := TTyUserSettings.Create(TyFPCodeUserDataDirectory);
    try
      Saved.Load;
      Saved.LayoutBottomPage := Page;
      Saved.ToolWindowLayout := OldToolLayout;
      Saved.Save;
    finally
      Saved.Free;
    end;
    FForm := TQueuedTerminalMainForm.Create(nil);
    try
      AssertEquals(Page + ' falls back to the output panel', 'output',
        FForm.ShelfPageForTest);
      Bar := FindOwnedComponent(FForm, 'BottomBar') as TTyToolWindowBar;
      AssertTrue(Page + ' leaves the output window selected',
        Bar.ActiveWindow = FindOwnedComponent(FForm, 'OutputWin'));
      AssertNull(Page + ' brings no help window back',
        FindOwnedComponent(FForm, 'HelpWin'));
    finally
      FreeAndNil(FForm);
    end;
  end;
  FForm := TQueuedTerminalMainForm.Create(nil);
end;

procedure TMainFormTabKindsTests.ATextTabWithoutABodyIsRefused;
var
  Index: Integer;
  Refused: Boolean;
begin
  Index := FForm.EditorTabs.OpenText('no-such-body', 'Nothing');
  Refused := False;
  try
    FForm.RefreshDocumentStrip;
  except
    on ETyTabBodyError do
      Refused := True;
  end;
  FForm.EditorTabs.Close(Index);
  FForm.RefreshDocumentStrip;
  AssertTrue('an id with no body raises the tab body error', Refused);
end;

initialization
  RegisterTest(TMainFormTabKindsTests);
end.
