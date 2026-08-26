unit test_mainform_startcenter;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, fpcunit, testregistry,
  ATSynEdit, tyControls.Memo,
  tyfpcode.core.settings, tyfpcode.mainform, test_support;

type
  TTyControlAccess = class(TControl);

  TMainFormStartCenterTests = class(TTestCase)
  private
    FForm: TMainForm;
    FRoot: string;
    FSettingsExisted: Boolean;
    FSettingsPath: string;
    FSettingsSnapshot: RawByteString;
    function ChildNamed(const AName: string): TControl;
    function CountEditors: Integer;
    function WriteSource(const AName, AText: string): string;
    procedure RestoreUserSettings;
    procedure SnapshotUserSettings;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TheStartCenterIsVisibleWhenTheWorkbenchOpens;
    procedure OpeningAPascalFileHidesTheStartCenter;
    procedure TheStartCenterButtonBringsItBack;
    procedure AWorkbenchWithNoToolchainStillOpensAndEditsPascal;
    procedure TheWorkbenchStillConstructsExactlyOneCodeEditor;
    procedure TheDocumentStripShowsOneButtonPerOpenDocument;
    procedure ClickingADocumentButtonActivatesThatDocument;
    procedure TheEditorCountStaysOneWithSeveralDocumentsOpen;
    procedure ADocumentButtonMarksItsDirtyState;
    procedure TheProjectExplorerIsItsOwnLeftPanel;
    procedure TheOutlineIsItsOwnPanelBelowTheProjectExplorer;
    procedure OpeningAProjectSkipsTheDocumentStrip;
    procedure OpeningAProjectFillsTheProjectExplorer;
    procedure ACommandLinePathThatIsMissingReportsAndCarriesOn;
    procedure ACommandLineProjectPathOpensAsAProject;
  end;

implementation

const
  StartCenterHostName = 'StartCenterHost';
  StartCenterButtonName = 'StartCenterButton';
  ProjectHostName = 'ProjectHost';
  OutlineHostName = 'OutlineHost';

procedure TMainFormStartCenterTests.SnapshotUserSettings;
begin
  FSettingsPath := TyFPCodeUserDataDirectory + UserSettingsFileName;
  FSettingsExisted := FileExists(FSettingsPath);
  FSettingsSnapshot := '';
  if FSettingsExisted then
    FSettingsSnapshot := ReadTestFile(FSettingsPath);
end;

procedure TMainFormStartCenterTests.RestoreUserSettings;
begin
  if FSettingsPath = '' then
    Exit;
  if FSettingsExisted then
    WriteTestFile(FSettingsPath, FSettingsSnapshot)
  else if FileExists(FSettingsPath) then
    SysUtils.DeleteFile(FSettingsPath);
end;

procedure TMainFormStartCenterTests.SetUp;
begin
  inherited SetUp;
  SnapshotUserSettings;
  FRoot := CreateTestDirectory('tyfpcode-workbench-');
  FForm := TMainForm.Create(nil);
end;

procedure TMainFormStartCenterTests.TearDown;
var
  FailedPath: string;
  Removed: Boolean;
  StateDirectory: string;
begin
  StateDirectory := '';
  if Assigned(FForm) and FForm.Workspace.IsOpen then
    StateDirectory := FForm.Workspace.StateDirectory;
  FForm.Free;
  FForm := nil;
  if StateDirectory <> '' then
    RemoveTestTree(StateDirectory,
      GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  RestoreUserSettings;
  Removed := RemoveTestTree(FRoot,
    GetTickCount64 + TestTreeRemovalDeadlineMs, FailedPath);
  inherited TearDown;
  AssertTrue('the workbench temp directory is removed: ' + FailedPath,
    Removed);
end;

function TMainFormStartCenterTests.ChildNamed(const AName: string): TControl;
var
  Found: TComponent;
begin
  Found := FForm.FindComponent(AName);
  AssertNotNull('the workbench child ' + AName + ' is reachable by name',
    Found);
  AssertTrue('the workbench child ' + AName + ' is a control',
    Found is TControl);
  Result := TControl(Found);
end;

function TMainFormStartCenterTests.CountEditors: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FForm.ComponentCount - 1 do
    if FForm.Components[I] is TATSynEdit then
      Inc(Result);
end;

function TMainFormStartCenterTests.WriteSource(const AName,
  AText: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FRoot) + AName;
  WriteTestFile(Result, RawByteString(AText));
end;

procedure TMainFormStartCenterTests.TheStartCenterIsVisibleWhenTheWorkbenchOpens;
begin
  AssertTrue('the start center greets the user on launch',
    ChildNamed(StartCenterHostName).Visible);
  AssertEquals('the start center host paints no name as a caption', '',
    ChildNamed(StartCenterHostName).Caption);
  AssertEquals('the start center button keeps its own caption',
    'Start Center', ChildNamed(StartCenterButtonName).Caption);
end;

procedure TMainFormStartCenterTests.OpeningAPascalFileHidesTheStartCenter;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('hello.lpr',
    'program hello;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  AssertFalse('opening a file dismisses the start center',
    ChildNamed(StartCenterHostName).Visible);
end;

procedure TMainFormStartCenterTests.TheStartCenterButtonBringsItBack;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('hello.lpr',
    'program hello;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the fixture opens', FForm.OpenDocument(SourcePath));
  AssertFalse('the start center is dismissed',
    ChildNamed(StartCenterHostName).Visible);
  TTyControlAccess(ChildNamed(StartCenterButtonName)).Click;
  AssertTrue('the start center is recoverable',
    ChildNamed(StartCenterHostName).Visible);
  TTyControlAccess(ChildNamed(StartCenterButtonName)).Click;
  AssertFalse('the start center toggles back off',
    ChildNamed(StartCenterHostName).Visible);
end;

procedure TMainFormStartCenterTests.AWorkbenchWithNoToolchainStillOpensAndEditsPascal;
var
  SourcePath: string;
begin
  SourcePath := WriteSource('readable.pas',
    'unit readable;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10);
  AssertTrue('a Pascal file opens with the start center on screen',
    FForm.OpenDocument(SourcePath));
  AssertNotNull('a document is bound', FForm.Controller.Document);
  AssertEquals('the whole file is available for reading', 4,
    Length(FForm.Controller.Document.Text) -
    Length(StringReplace(string(FForm.Controller.Document.Text), #10, '',
    [rfReplaceAll])));
  FForm.Controller.Document.ReplaceText(
    'unit readable;'#13#10'interface'#13#10'implementation'#13#10#13#10'end.'#13#10);
  AssertTrue('the document accepts an edit without any toolchain',
    FForm.Controller.Document.Modified);
  AssertTrue('the edited document can be saved without any toolchain',
    FForm.Controller.CanSave);
end;

procedure TMainFormStartCenterTests.TheWorkbenchStillConstructsExactlyOneCodeEditor;
var
  I: Integer;
  Memos: Integer;
begin
  AssertEquals('the workbench constructs exactly one ATSynEdit', 1,
    CountEditors);
  Memos := 0;
  for I := 0 to FForm.ComponentCount - 1 do
    if FForm.Components[I] is TTyMemo then
      Inc(Memos);
  AssertEquals('output, start center, recovery, project and outline are ' +
    'TyControls memos', 5, Memos);
end;

procedure TMainFormStartCenterTests.TheProjectExplorerIsItsOwnLeftPanel;
begin
  AssertTrue('the project host exists',
    Assigned(ChildNamed(ProjectHostName)));
  AssertEquals('the project host is aligned to the left', Ord(alLeft),
    Ord(ChildNamed(ProjectHostName).Align));
  AssertTrue('the project host is not inside the code host',
    ChildNamed(ProjectHostName).Parent <> ChildNamed('CodeHost'));
end;

procedure TMainFormStartCenterTests.TheOutlineIsItsOwnPanelBelowTheProjectExplorer;
begin
  AssertTrue('the outline host exists',
    Assigned(ChildNamed(OutlineHostName)));
  AssertEquals('it sits below the project explorer', Ord(alBottom),
    Ord(ChildNamed(OutlineHostName).Align));
  AssertTrue('and it lives inside the project host',
    ChildNamed(OutlineHostName).Parent = ChildNamed(ProjectHostName));
end;

procedure TMainFormStartCenterTests.OpeningAProjectSkipsTheDocumentStrip;
var
  Buttons: Integer;
  I: Integer;
begin
  AssertTrue('the start center is up at launch',
    ChildNamed(StartCenterHostName).Visible);
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  AssertFalse('opening a project hides the start center',
    ChildNamed(StartCenterHostName).Visible);
  AssertTrue('the controller holds the project',
    Assigned(FForm.Controller.Project));

  Buttons := 0;
  for I := 0 to FForm.ComponentCount - 1 do
    if (FForm.Components[I] is TControl) and
      (Copy(FForm.Components[I].Name, 1, 14) = 'DocumentButton') and
      TControl(FForm.Components[I]).Visible then
      Inc(Buttons);
  AssertEquals('a project does not enter the document strip', 0, Buttons);
end;

procedure TMainFormStartCenterTests.OpeningAProjectFillsTheProjectExplorer;
var
  Memo: TTyMemo;
begin
  AssertTrue('the corpus project must open',
    FForm.OpenDocument(LpiFixturePath('build_modes.lpi')));
  Memo := ChildNamed('ProjectMemo') as TTyMemo;
  AssertTrue('the explorer names the project',
    Pos('build modes', Memo.Lines.Text) > 0);
  AssertTrue('the explorer lists a declared file',
    Pos('build_modes.lpr', Memo.Lines.Text) > 0);
  AssertTrue('the explorer marks the default build mode',
    Pos('Debug', Memo.Lines.Text) > 0);
end;

procedure TMainFormStartCenterTests.ACommandLinePathThatIsMissingReportsAndCarriesOn;
var
  Memo: TTyMemo;
begin
  FForm.OpenFromCommandLine(IncludeTrailingPathDelimiter(FRoot) +
    'there-is-no-such-file.lpi');
  Memo := ChildNamed('OutputMemo') as TTyMemo;
  AssertTrue('the missing path is reported into output',
    Pos('there-is-no-such-file.lpi', Memo.Lines.Text) > 0);
  AssertTrue('the start center is still up',
    ChildNamed(StartCenterHostName).Visible);
  AssertFalse('no project was opened',
    Assigned(FForm.Controller.Project));
end;

procedure TMainFormStartCenterTests.ACommandLineProjectPathOpensAsAProject;
begin
  FForm.OpenFromCommandLine(LpiFixturePath('build_modes.lpi'));
  AssertTrue('the project opened', Assigned(FForm.Controller.Project));
  AssertEquals('it opened as a project, not a document', 0,
    FForm.Controller.Documents.Count);
end;

procedure TMainFormStartCenterTests.TheDocumentStripShowsOneButtonPerOpenDocument;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.lpr',
    'program first;'#13#10'begin'#13#10'end.'#13#10);
  SecondPath := WriteSource('second.lpr',
    'program second;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second opens', FForm.OpenDocument(SecondPath));
  AssertEquals('the strip shows both documents', 'first.lpr',
    ChildNamed('DocumentButton0').Caption);
  AssertEquals('in the order they were opened', 'second.lpr',
    ChildNamed('DocumentButton1').Caption);
  AssertTrue('the strip is visible once a document is open',
    ChildNamed('DocumentStrip').Visible);
end;

procedure TMainFormStartCenterTests.ClickingADocumentButtonActivatesThatDocument;
var
  FirstPath, SecondPath: string;
begin
  FirstPath := WriteSource('first.lpr',
    'program first;'#13#10'begin'#13#10'end.'#13#10);
  SecondPath := WriteSource('second.lpr',
    'program second;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the first opens', FForm.OpenDocument(FirstPath));
  AssertTrue('the second opens', FForm.OpenDocument(SecondPath));
  AssertEquals('the second is active', ExpandFileName(SecondPath),
    FForm.Controller.Document.Path);
  TTyControlAccess(ChildNamed('DocumentButton0')).Click;
  AssertEquals('clicking the first activates it', ExpandFileName(FirstPath),
    FForm.Controller.Document.Path);
end;

procedure TMainFormStartCenterTests.TheEditorCountStaysOneWithSeveralDocumentsOpen;
var
  I: Integer;
  Path: string;
begin
  for I := 1 to 4 do
  begin
    Path := WriteSource(Format('unit%d.pas', [I]),
      Format('unit unit%d;'#13#10'interface'#13#10'implementation'#13#10'end.'#13#10,
        [I]));
    AssertTrue('each document opens', FForm.OpenDocument(Path));
  end;
  AssertEquals('four documents are open', 4,
    FForm.Controller.Documents.Count);
  AssertEquals('the workbench still constructs exactly one ATSynEdit', 1,
    CountEditors);
end;

procedure TMainFormStartCenterTests.ADocumentButtonMarksItsDirtyState;
var
  Path: string;
begin
  Path := WriteSource('first.lpr',
    'program first;'#13#10'begin'#13#10'end.'#13#10);
  AssertTrue('the document opens', FForm.OpenDocument(Path));
  AssertEquals('a clean document has no marker', 'first.lpr',
    ChildNamed('DocumentButton0').Caption);
  FForm.Controller.Document.ReplaceText(
    UnicodeString('program first;'#13#10'begin'#13#10'end.'#13#10#13#10));
  FForm.RefreshDocumentStrip;
  AssertEquals('a modified document is marked', '*first.lpr',
    ChildNamed('DocumentButton0').Caption);
end;


initialization
  RegisterTest(TMainFormStartCenterTests);

end.
