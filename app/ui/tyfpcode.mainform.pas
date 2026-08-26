unit tyfpcode.mainform;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, Controls, ExtCtrls, StdCtrls, LCLType,
  tyControls.Form, tyControls.Panel, tyControls.Button,
  tyControls.Splitter, tyControls.StatusBar, tyControls.Memo,
  ATSynEdit, ATSynEdit_Carets, ATStringProc,
  tyfpcode.app.controller, tyfpcode.lang.protocol, tyfpcode.app.recovery,
  tyfpcode.app.startcenter,
  tyfpcode.core.find, tyfpcode.core.journal, tyfpcode.core.session,
  tyfpcode.core.settings, tyfpcode.core.toolchainregistry,
  tyfpcode.core.workspace,
  tyfpcode.ui.outlineview, tyfpcode.ui.projectview, tyfpcode.ui.recoveryview,
  tyfpcode.ui.startcenterview;

type
  TMainForm = class(TTyForm)
    AppTitleBar: TTyTitleBar;
    Surface: TTyFormSurface;
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormCreate(Sender: TObject);
  private
    FCommandBar: TTyPanel;
    FOpenButton: TTyButton;
    FSaveButton: TTyButton;
    FBuildButton: TTyButton;
    FRunButton: TTyButton;
    FStopButton: TTyButton;
    FCodeHost: TTyPanel;
    FCodeHeader: TTyPanel;
    FDocumentButtons: array of TTyButton;
    FDocumentStrip: TTyPanel;
    FFindBar: TTyPanel;
    FFindButton: TTyButton;
    FFindColumn: Integer;
    FFindEdit: TEdit;
    FFindLine: Integer;
    FFindNeedle: string;
    FFindNextButton: TTyButton;
    FFindPath: string;
    FFinder: TTyFinder;
    FJournal: TTyJournal;
    FDiscardRecoveryButton: TTyButton;
    FDismissRecoveryButton: TTyButton;
    FRecoverButton: TTyButton;
    FRecoveryActions: TTyPanel;
    FRecoveryDismissed: Boolean;
    FRecoveryHost: TTyPanel;
    FRecoveryMemo: TTyMemo;
    FRecoveryModel: TTyRecoveryModel;
    FRecoveryPending: Boolean;
    FRecoveryView: TTyRecoveryView;
    FSession: TTySession;
    FWorkspace: TTyWorkspace;
    FCodeEditor: TATSynEdit;
    FOutputHost: TTyPanel;
    FOutputHeader: TTyPanel;
    FOutputMemo: TTyMemo;
    FOutputSplitter: TTySplitter;
    FProjectHeader: TTyPanel;
    FProjectHost: TTyPanel;
    FProjectMemo: TTyMemo;
    FProjectSplitter: TTySplitter;
    FProjectView: TTyProjectView;
    FOutlineHeader: TTyPanel;
    FOutlineHost: TTyPanel;
    FOutlineMemo: TTyMemo;
    FOutlineView: TTyOutlineView;
    FCompletionDismiss: Boolean;
    FCompletionHost: TTyPanel;
    FCompletionList: TListBox;
    FCompletionPrefix: string;
    FCompleteButton: TTyButton;
    FDefinitionButton: TTyButton;
    FReferencesButton: TTyButton;
    FDialogs: ITyAppDialogs;
    FStatusBar: TTyStatusBar;
    FPollTimer: TTimer;
    FController: TAppController;
    FBindToolchainButton: TTyButton;
    FRegistry: TTyToolchainRegistry;
    FSettings: TTyUserSettings;
    FStartCenterButton: TTyButton;
    FStartCenterHeader: TTyPanel;
    FStartCenterHost: TTyPanel;
    FStartCenterMemo: TTyMemo;
    FStartCenterModel: TTyStartCenterModel;
    FStartCenterRevision: QWord;
    FStartCenterView: TTyStartCenterView;
    FToolchains: ITyToolchainSource;
    function CreateCommandButton(const ACaption: string; ALeft: Integer): TTyButton;
    procedure HandleBindToolchainClick(Sender: TObject);
    procedure HandleStartCenterClick(Sender: TObject);
    procedure RefreshStartCenter;
    procedure ShowStartCenter(AVisible: Boolean);
    procedure HandleBuildClick(Sender: TObject);
    procedure AdoptWorkspaceFor(const APath: string);
    procedure AfterDocumentOpened(const APath: string);
    procedure AfterProjectOpened(const APath: string);
    procedure RefreshProjectExplorer;
    procedure RefreshOutline;
    procedure HandleOutlineActivate(Sender: TObject);
    procedure HandleCompletionKey(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure CommitCompletion;
    procedure ShowCompletion(const AItems: TTyLangItems);
    procedure HideCompletion;
    procedure RequestCompletion;
    procedure HandleCompleteClick(Sender: TObject);
    procedure HandleCompletionCommit(Sender: TObject);
    procedure HandleCompletionExit(Sender: TObject);
    procedure HandleDefinitionClick(Sender: TObject);
    procedure HandleReferencesClick(Sender: TObject);
    procedure HandleDocumentButtonClick(Sender: TObject);
    procedure HandleDiscardRecoveryClick(Sender: TObject);
    procedure HandleDismissRecoveryClick(Sender: TObject);
    procedure HandleFindClick(Sender: TObject);
    procedure HandleFindNextClick(Sender: TObject);
    procedure HandleRecoverClick(Sender: TObject);
    procedure RefreshRecentFiles;
    procedure RefreshRecovery;
    procedure HandleOpenClick(Sender: TObject);
    procedure HandleOutputActivate(Sender: TObject);
    procedure HandlePollTimer(Sender: TObject);
    procedure HandleRunClick(Sender: TObject);
    procedure HandleSaveClick(Sender: TObject);
    procedure HandleStopClick(Sender: TObject);
    procedure RefreshCommandState;
  public
    destructor Destroy; override;
    function OpenDocument: Boolean; overload;
    function OpenDocument(const APath: string): Boolean; overload;
    procedure OpenFromCommandLine(const APath: string);
    procedure Poll;
    procedure RefreshDocumentStrip;
    property Controller: TAppController read FController;
    property Settings: TTyUserSettings read FSettings;
    property Workspace: TTyWorkspace read FWorkspace;
  end;

var
  MainForm: TMainForm;

implementation

uses
  SysUtils, Dialogs,
  tyfpcode.core.discovery, tyfpcode.core.process, tyfpcode.core.version,
  tyfpcode.ui.editorview, tyfpcode.ui.outputview;

{$R *.lfm}

const
  PascalSourceFilter =
    'Pascal source and Lazarus projects (*.lpr;*.pas;*.pp;*.lpi)' +
    '|*.lpr;*.pas;*.pp;*.lpi|All files (*.*)|*.*';
  ProjectFileExtension = '.lpi';
  MainFormCommandLineMissingFormat =
    'The file named on the command line was not found: %s';
  PollIntervalMs = 50;

type
  TWorkbenchDialogs = class(TInterfacedObject, ITyAppDialogs)
  private
    FOwner: TCustomForm;
  public
    constructor Create(AOwner: TCustomForm);
    function AskOpenPath(out APath: string): Boolean;
    function AskSavePath(const ASuggestedPath: string;
      out APath: string): Boolean;
    function AskUnsavedChanges(const APath: string): TTyUnsavedChoice;
    procedure ReportMessage(const AMessage: string);
  end;

constructor TWorkbenchDialogs.Create(AOwner: TCustomForm);
begin
  inherited Create;
  FOwner := AOwner;
end;

function TWorkbenchDialogs.AskOpenPath(out APath: string): Boolean;
var
  Dialog: TOpenDialog;
begin
  APath := '';
  Dialog := TOpenDialog.Create(FOwner);
  try
    Dialog.Title := 'Open Pascal source';
    Dialog.Filter := PascalSourceFilter;
    Dialog.Options := Dialog.Options + [ofFileMustExist, ofPathMustExist];
    Result := Dialog.Execute;
    if Result then
      APath := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

function TWorkbenchDialogs.AskSavePath(const ASuggestedPath: string;
  out APath: string): Boolean;
var
  Dialog: TSaveDialog;
begin
  APath := '';
  Dialog := TSaveDialog.Create(FOwner);
  try
    Dialog.Title := 'Save Pascal source as';
    Dialog.Filter := PascalSourceFilter;
    Dialog.Options := Dialog.Options + [ofOverwritePrompt, ofPathMustExist];
    Dialog.InitialDir := ExtractFileDir(ASuggestedPath);
    Dialog.FileName := ExtractFileName(ASuggestedPath);
    Result := Dialog.Execute;
    if Result then
      APath := Dialog.FileName;
  finally
    Dialog.Free;
  end;
end;

function TWorkbenchDialogs.AskUnsavedChanges(
  const APath: string): TTyUnsavedChoice;
begin
  case MessageDlg('TyFPCode',
    'Save the changes to ' + APath + ' before continuing?', mtConfirmation,
    [mbYes, mbNo, mbCancel], 0) of
    mrYes: Result := tucSave;
    mrNo: Result := tucDiscard;
  else
    Result := tucCancel;
  end;
end;

procedure TWorkbenchDialogs.ReportMessage(const AMessage: string);
begin
  MessageDlg('TyFPCode', AMessage, mtInformation, [mbOK], 0);
end;

function WorkerPath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'tyfpcode-langworker.exe';
end;

function ShortProductVersion: string;
var
  Space: Integer;
begin
  Result := TyFPCodeFullVersion;
  Space := Pos(' ', Result);
  if Space > 1 then
    Result := Copy(Result, 1, Space - 1);
end;

destructor TMainForm.Destroy;
var
  Index: Integer;
begin
  if Assigned(FPollTimer) then
    FPollTimer.Enabled := False;
  SetLength(FDocumentButtons, 0);
  if Assigned(FSession) and Assigned(FController) then
  begin
    FSession.Capture(FController.Documents);
    FSession.Save;
  end;
  if Assigned(FJournal) and Assigned(FController) then
    for Index := 0 to FController.Documents.Count - 1 do
      if FController.Documents[Index].Modified then
        FJournal.Discard(FController.Documents[Index]);
  FController.Free;
  FController := nil;
  FDialogs := nil;
  FStartCenterModel.Free;
  FStartCenterModel := nil;
  FStartCenterView.Free;
  FStartCenterView := nil;
  FRecoveryView.Free;
  FRecoveryView := nil;
  FProjectView.Free;
  FProjectView := nil;
  FOutlineView.Free;
  FOutlineView := nil;
  FRecoveryModel.Free;
  FRecoveryModel := nil;
  FJournal.Free;
  FJournal := nil;
  FSession.Free;
  FSession := nil;
  FFinder.Free;
  FFinder := nil;
  FToolchains := nil;
  FSettings.Free;
  FSettings := nil;
  FRegistry.Free;
  FRegistry := nil;
  FWorkspace.Free;
  FWorkspace := nil;
  inherited Destroy;
end;

function TMainForm.CreateCommandButton(const ACaption: string;
  ALeft: Integer): TTyButton;
begin
  Result := TTyButton.Create(Self);
  Result.Parent := FCommandBar;
  Result.SetBounds(ALeft, 7, 84, 30);
  Result.Caption := ACaption;
end;

procedure TMainForm.FormCreate(Sender: TObject);
var
  EditorView: TTyEditorView;
  OutputView: TTyOutputView;
begin
  FCommandBar := TTyPanel.Create(Self);
  FCommandBar.Name := 'CommandBar';
  FCommandBar.Caption := '';
  FCommandBar.Parent := Surface;
  FCommandBar.Height := 44;
  FCommandBar.Top := AppTitleBar.Height;
  FCommandBar.Align := alTop;

  FOpenButton := CreateCommandButton('Open', 12);
  FSaveButton := CreateCommandButton('Save', 104);
  FBuildButton := CreateCommandButton('Build', 196);
  FRunButton := CreateCommandButton('Run', 288);
  FStopButton := CreateCommandButton('Stop', 380);
  FStartCenterButton := CreateCommandButton('Start Center', 472);
  FStartCenterButton.Name := 'StartCenterButton';
  FStartCenterButton.Caption := 'Start Center';
  FBindToolchainButton := CreateCommandButton('Bind Toolchain', 564);
  FBindToolchainButton.Name := 'BindToolchainButton';
  FBindToolchainButton.Caption := 'Bind Toolchain';

  FFindButton := CreateCommandButton('Find', 656);
  FCompleteButton := CreateCommandButton('Complete', 748);
  FCompleteButton.Name := 'CompleteButton';
  FCompleteButton.Caption := 'Complete';
  FDefinitionButton := CreateCommandButton('Definition', 840);
  FDefinitionButton.Name := 'DefinitionButton';
  FDefinitionButton.Caption := 'Definition';
  FReferencesButton := CreateCommandButton('References', 932);
  FReferencesButton.Name := 'ReferencesButton';
  FReferencesButton.Caption := 'References';
  FFindButton.Name := 'FindButton';
  FFindButton.Caption := 'Find';
  FBindToolchainButton.Name := 'BindToolchainButton';
  FBindToolchainButton.Caption := 'Bind Toolchain';

  FStatusBar := TTyStatusBar.Create(Self);
  FStatusBar.Name := 'StatusBarControl';
  FStatusBar.Caption := '';
  FStatusBar.Parent := Surface;
  FStatusBar.Top := Surface.ClientHeight - FStatusBar.Height;
  FStatusBar.Align := alBottom;
  FStatusBar.SimplePanel := True;
  FStatusBar.SimpleText := 'Ready';

  FOutputHost := TTyPanel.Create(Self);
  FOutputHost.Name := 'OutputHost';
  FOutputHost.Caption := '';
  FOutputHost.Parent := Surface;
  FOutputHost.Height := 220;
  FOutputHost.Top := FStatusBar.Top - FOutputHost.Height;
  FOutputHost.Align := alBottom;

  FOutputHeader := TTyPanel.Create(Self);
  FOutputHeader.Parent := FOutputHost;
  FOutputHeader.Align := alTop;
  FOutputHeader.Height := 28;
  FOutputHeader.Caption := 'Output / Problems';
  FOutputHeader.Alignment := taLeftJustify;

  FOutputMemo := TTyMemo.Create(Self);
  FOutputMemo.Name := 'OutputMemo';
  FOutputMemo.Parent := FOutputHost;
  FOutputMemo.Align := alClient;
  FOutputMemo.Font.Name := 'Consolas';
  FOutputMemo.Font.Size := 10;
  FOutputMemo.ReadOnly := True;
  FOutputMemo.WordWrap := False;
  FOutputMemo.ScrollBars := ssAutoBoth;
  FOutputMemo.OnDblClick := @HandleOutputActivate;

  FOutputSplitter := TTySplitter.Create(Self);
  FOutputSplitter.Name := 'OutputSplitter';
  FOutputSplitter.Caption := '';
  FOutputSplitter.Parent := Surface;
  FOutputSplitter.Height := 5;
  FOutputSplitter.Top := FOutputHost.Top - FOutputSplitter.Height;
  FOutputSplitter.Align := alBottom;
  FOutputSplitter.MinSize := 120;

  FProjectHost := TTyPanel.Create(Self);
  FProjectHost.Name := 'ProjectHost';
  FProjectHost.Caption := '';
  FProjectHost.Parent := Surface;
  FProjectHost.Align := alLeft;
  FProjectHost.Width := 240;

  FProjectHeader := TTyPanel.Create(Self);
  FProjectHeader.Parent := FProjectHost;
  FProjectHeader.Align := alTop;
  FProjectHeader.Height := 28;
  FProjectHeader.Caption := 'Project';
  FProjectHeader.Alignment := taLeftJustify;

  FProjectMemo := TTyMemo.Create(Self);
  FProjectMemo.Name := 'ProjectMemo';
  FProjectMemo.Parent := FProjectHost;
  FProjectMemo.Align := alClient;
  FProjectMemo.ReadOnly := True;

  FOutlineHost := TTyPanel.Create(Self);
  FOutlineHost.Name := 'OutlineHost';
  FOutlineHost.Caption := '';
  FOutlineHost.Parent := FProjectHost;
  FOutlineHost.Align := alBottom;
  FOutlineHost.Height := 200;

  FOutlineHeader := TTyPanel.Create(Self);
  FOutlineHeader.Parent := FOutlineHost;
  FOutlineHeader.Align := alTop;
  FOutlineHeader.Height := 28;
  FOutlineHeader.Caption := 'Outline';
  FOutlineHeader.Alignment := taLeftJustify;

  FOutlineMemo := TTyMemo.Create(Self);
  FOutlineMemo.Name := 'OutlineMemo';
  FOutlineMemo.Parent := FOutlineHost;
  FOutlineMemo.Align := alClient;
  FOutlineMemo.ReadOnly := True;
  FOutlineMemo.OnDblClick := @HandleOutlineActivate;

  FProjectSplitter := TTySplitter.Create(Self);
  FProjectSplitter.Name := 'ProjectSplitter';
  FProjectSplitter.Caption := '';
  FProjectSplitter.Parent := Surface;
  FProjectSplitter.Align := alLeft;
  FProjectSplitter.MinSize := 120;

  FCodeHost := TTyPanel.Create(Self);
  FCodeHost.Name := 'CodeHost';
  FCodeHost.Parent := Surface;
  FCodeHost.Align := alClient;

  FCodeHeader := TTyPanel.Create(Self);
  FCodeHeader.Parent := FCodeHost;
  FCodeHeader.Align := alTop;
  FCodeHeader.Height := 28;
  FCodeHeader.Caption := 'Code';
  FCodeHeader.Alignment := taLeftJustify;

  FDocumentStrip := TTyPanel.Create(Self);
  FDocumentStrip.Name := 'DocumentStrip';
  FDocumentStrip.Caption := '';
  FDocumentStrip.Parent := FCodeHost;
  FDocumentStrip.Height := 30;
  FDocumentStrip.Top := FCodeHeader.Height;
  FDocumentStrip.Align := alTop;
  FDocumentStrip.Visible := False;

  FCodeEditor := TATSynEdit.Create(Self);
  FCodeEditor.Parent := FCodeHost;
  FCodeEditor.Align := alClient;
  FCodeEditor.Font.Name := 'Consolas';
  FCodeEditor.Font.Size := 10;
  FCodeEditor.OptRulerVisible := False;
  FCodeEditor.OptWrapMode := TATEditorWrapMode.ModeOff;

  FStartCenterHost := TTyPanel.Create(Self);
  FStartCenterHost.Name := 'StartCenterHost';
  FStartCenterHost.Caption := '';
  FStartCenterHost.Parent := FCodeHost;
  FStartCenterHost.Align := alClient;

  FStartCenterHeader := TTyPanel.Create(Self);
  FStartCenterHeader.Parent := FStartCenterHost;
  FStartCenterHeader.Caption := 'Start Center';
  FStartCenterHeader.Alignment := taLeftJustify;
  FStartCenterHeader.Height := 28;
  FStartCenterHeader.Top := 0;
  FStartCenterHeader.Align := alTop;

  FStartCenterMemo := TTyMemo.Create(Self);
  FStartCenterMemo.Parent := FStartCenterHost;
  FStartCenterMemo.Align := alClient;
  FStartCenterMemo.Font.Name := 'Consolas';
  FStartCenterMemo.Font.Size := 10;
  FStartCenterMemo.ReadOnly := True;
  FStartCenterMemo.WordWrap := False;
  FStartCenterMemo.ScrollBars := ssAutoBoth;

  FFindBar := TTyPanel.Create(Self);
  FFindBar.Name := 'FindBar';
  FFindBar.Caption := '';
  FFindBar.Parent := FCodeHost;
  FFindBar.Height := 32;
  FFindBar.Top := FCodeHeader.Height + FDocumentStrip.Height;
  FFindBar.Align := alTop;
  FFindBar.Visible := False;

  FFindEdit := TEdit.Create(Self);
  FFindEdit.Name := 'FindEdit';
  FFindEdit.Text := '';
  FFindEdit.Parent := FFindBar;
  FFindEdit.SetBounds(8, 4, 260, 24);

  FFindNextButton := TTyButton.Create(Self);
  FFindNextButton.Name := 'FindNextButton';
  FFindNextButton.Caption := 'Next';
  FFindNextButton.Parent := FFindBar;
  FFindNextButton.SetBounds(276, 3, 84, 26);

  FRecoveryHost := TTyPanel.Create(Self);
  FRecoveryHost.Name := 'RecoveryHost';
  FRecoveryHost.Caption := '';
  FRecoveryHost.Parent := FCodeHost;
  FRecoveryHost.Align := alClient;
  FRecoveryHost.Visible := False;

  FRecoveryActions := TTyPanel.Create(Self);
  FRecoveryActions.Name := 'RecoveryActions';
  FRecoveryActions.Caption := '';
  FRecoveryActions.Parent := FRecoveryHost;
  FRecoveryActions.Height := 36;
  FRecoveryActions.Align := alTop;

  FRecoverButton := TTyButton.Create(Self);
  FRecoverButton.Name := 'RecoverButton';
  FRecoverButton.Caption := 'Recover';
  FRecoverButton.Parent := FRecoveryActions;
  FRecoverButton.SetBounds(8, 5, 96, 26);

  FDiscardRecoveryButton := TTyButton.Create(Self);
  FDiscardRecoveryButton.Name := 'DiscardRecoveryButton';
  FDiscardRecoveryButton.Caption := 'Discard';
  FDiscardRecoveryButton.Parent := FRecoveryActions;
  FDiscardRecoveryButton.SetBounds(112, 5, 96, 26);

  FDismissRecoveryButton := TTyButton.Create(Self);
  FDismissRecoveryButton.Name := 'DismissRecoveryButton';
  FDismissRecoveryButton.Caption := 'Not Now';
  FDismissRecoveryButton.Parent := FRecoveryActions;
  FDismissRecoveryButton.SetBounds(216, 5, 96, 26);

  FRecoveryMemo := TTyMemo.Create(Self);
  FRecoveryMemo.Name := 'RecoveryMemo';
  FRecoveryMemo.Parent := FRecoveryHost;
  FRecoveryMemo.Align := alClient;
  FRecoveryMemo.Font.Name := 'Consolas';
  FRecoveryMemo.Font.Size := 10;
  FRecoveryMemo.ReadOnly := True;
  FRecoveryMemo.WordWrap := False;
  FRecoveryMemo.ScrollBars := ssAutoBoth;

  FRegistry := TTyToolchainRegistry.Create;
  FSettings := TTyUserSettings.Create(TyFPCodeUserDataDirectory);
  FSettings.Load;

  FWorkspace := TTyWorkspace.Create;
  FFinder := TTyFinder.Create;
  FRecoveryModel := TTyRecoveryModel.Create;
  FRecoveryView := TTyRecoveryView.Create(FRecoveryMemo);

  EditorView := TTyEditorView.Create(FCodeEditor);
  OutputView := TTyOutputView.Create(FOutputMemo);
  FToolchains := TFpcToolchainSource.Create(FRegistry, FSettings);
  FDialogs := TWorkbenchDialogs.Create(Self);
  FController := TAppController.Create(EditorView, OutputView,
    FDialogs, FToolchains,
    TProcessSessionFactory.Create, ShortProductVersion, '', WorkerPath);

  FProjectView := TTyProjectView.Create(FProjectMemo);
  FCompletionHost := TTyPanel.Create(Self);
  FCompletionHost.Name := 'CompletionHost';
  FCompletionHost.Caption := '';
  FCompletionHost.Parent := FCodeHost;
  FCompletionHost.Align := alNone;
  FCompletionHost.Width := 260;
  FCompletionHost.Height := 160;
  FCompletionHost.Visible := False;

  FCompletionList := TListBox.Create(Self);
  FCompletionList.Name := 'CompletionList';
  FCompletionList.Parent := FCompletionHost;
  FCompletionList.Align := alClient;

  KeyPreview := True;
  OnKeyDown := @HandleCompletionKey;
  FCompletionList.OnDblClick := @HandleCompletionCommit;
  FCompletionList.OnExit := @HandleCompletionExit;

  FOutlineView := TTyOutlineView.Create(FOutlineMemo);
  RefreshProjectExplorer;
  RefreshOutline;
  FStartCenterView := TTyStartCenterView.Create(FStartCenterMemo);
  FStartCenterModel := TTyStartCenterModel.Create(
    TTyToolchainDiscovery.Create(TProcessSessionFactory.Create), FRegistry,
    FToolchains);
  FStartCenterModel.StartDiscovery;
  FStartCenterRevision := High(QWord);
  ShowStartCenter(True);
  RefreshStartCenter;

  FOpenButton.OnClick := @HandleOpenClick;
  FSaveButton.OnClick := @HandleSaveClick;
  FBuildButton.OnClick := @HandleBuildClick;
  FRunButton.OnClick := @HandleRunClick;
  FStopButton.OnClick := @HandleStopClick;
  FStartCenterButton.OnClick := @HandleStartCenterClick;
  FBindToolchainButton.OnClick := @HandleBindToolchainClick;
  FFindButton.OnClick := @HandleFindClick;
  FCompleteButton.OnClick := @HandleCompleteClick;
  FDefinitionButton.OnClick := @HandleDefinitionClick;
  FReferencesButton.OnClick := @HandleReferencesClick;
  FFindNextButton.OnClick := @HandleFindNextClick;
  FRecoverButton.OnClick := @HandleRecoverClick;
  FDiscardRecoveryButton.OnClick := @HandleDiscardRecoveryClick;
  FDismissRecoveryButton.OnClick := @HandleDismissRecoveryClick;
  RefreshRecentFiles;
  RefreshRecovery;

  FPollTimer := TTimer.Create(Self);
  FPollTimer.Interval := PollIntervalMs;
  FPollTimer.OnTimer := @HandlePollTimer;
  FPollTimer.Enabled := True;

  RefreshCommandState;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := FController.ConfirmClose;
end;

procedure TMainForm.RefreshCommandState;
var
  Status: string;
begin
  FOpenButton.Enabled := FController.CanOpen;
  FSaveButton.Enabled := FController.CanSave;
  FBuildButton.Enabled := FController.CanBuild;
  FRunButton.Enabled := FController.CanRun;
  FStopButton.Enabled := FController.CanStop;
  FStartCenterButton.Enabled := True;
  FBindToolchainButton.Enabled := False;
  if FStartCenterModel.Registry.Count > 0 then
    FBindToolchainButton.Enabled :=
      FStartCenterModel.Registry[0].Id <> FStartCenterModel.BoundToolchainId;
  Status := FController.StatusText;
  if FStatusBar.SimpleText <> Status then
    FStatusBar.SimpleText := Status;
end;

function TMainForm.OpenDocument: Boolean;
var
  Path: string;
begin
  Result := False;
  if not FController.CanOpen then
  begin
    FDialogs.ReportMessage(AppMessageOpenWhileBusy);
    Exit;
  end;
  if not FDialogs.AskOpenPath(Path) then
    Exit;
  Result := OpenDocument(Path);
end;

function TMainForm.OpenDocument(const APath: string): Boolean;
begin
  if SameText(ExtractFileExt(APath), ProjectFileExtension) then
  begin
    Result := FController.OpenProject(APath);
    if Result then
      AfterProjectOpened(APath);
    RefreshProjectExplorer;
    RefreshOutline;
    RefreshCommandState;
    Exit;
  end;
  Result := FController.OpenFile(APath);
  if Result then
    AfterDocumentOpened(APath);
  RefreshDocumentStrip;
  RefreshCommandState;
end;

procedure TMainForm.OpenFromCommandLine(const APath: string);
begin
  if not FileExists(APath) then
  begin
    FOutputMemo.Lines.Add(Format(MainFormCommandLineMissingFormat, [APath]));
    Exit;
  end;
  OpenDocument(ExpandFileName(APath));
end;

procedure TMainForm.RefreshProjectExplorer;
begin
  if Assigned(FProjectView) then
    FProjectView.Render(FController.Project);
end;

function IdentifierPrefixAt(AEditor: TATSynEdit): string;
var
  Line: UnicodeString;
  Caret, Scan: Integer;
begin
  Result := '';
  if AEditor.Carets.Count = 0 then
    Exit;
  if (AEditor.Carets[0].PosY < 0) or
    (AEditor.Carets[0].PosY >= AEditor.Strings.Count) then
    Exit;
  Line := AEditor.Strings.Lines[AEditor.Carets[0].PosY];
  Caret := AEditor.Carets[0].PosX;
  if Caret > Length(Line) then
    Caret := Length(Line);
  Scan := Caret;
  while (Scan >= 1) and (Scan <= Length(Line)) and
    (((Line[Scan] >= 'a') and (Line[Scan] <= 'z')) or
     ((Line[Scan] >= 'A') and (Line[Scan] <= 'Z')) or
     ((Line[Scan] >= '0') and (Line[Scan] <= '9')) or
     (Line[Scan] = '_')) do
    Dec(Scan);
  if Caret > Scan then
    Result := string(Copy(Line, Scan + 1, Caret - Scan));
end;

procedure TMainForm.HandleCompletionCommit(Sender: TObject);
begin
  CommitCompletion;
end;

procedure TMainForm.HandleCompletionExit(Sender: TObject);
begin
  FCompletionDismiss := True;
end;

procedure TMainForm.HandleCompleteClick(Sender: TObject);
begin
  RequestCompletion;
end;

procedure TMainForm.HandleDefinitionClick(Sender: TObject);
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    FOutputMemo.Lines.Add(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FController.GoToDefinition(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1);
end;

procedure TMainForm.HandleReferencesClick(Sender: TObject);
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    FOutputMemo.Lines.Add(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FController.RequestReferences(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1);
end;

procedure TMainForm.HideCompletion;
begin
  if not Assigned(FCompletionHost) then
    Exit;
  FCompletionHost.Visible := False;
  FCompletionPrefix := '';
  FCompletionDismiss := False;
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.ShowCompletion(const AItems: TTyLangItems);
var
  Anchor: TATPoint;
  Index: Integer;
begin
  if not Assigned(FCompletionHost) then
    Exit;
  FCompletionList.Items.BeginUpdate;
  try
    FCompletionList.Items.Clear;
    for Index := 0 to High(AItems) do
      FCompletionList.Items.Add(AItems[Index].Text);
  finally
    FCompletionList.Items.EndUpdate;
  end;
  if FCompletionList.Items.Count = 0 then
  begin
    HideCompletion;
    Exit;
  end;
  FCompletionList.ItemIndex := 0;
  if FCodeEditor.Carets.Count > 0 then
  begin
    Anchor := FCodeEditor.CaretPosToClientPos(
      Point(FCodeEditor.Carets[0].PosX, FCodeEditor.Carets[0].PosY));
    FCompletionHost.Left := FCodeEditor.Left + Anchor.X;
    FCompletionHost.Top := FCodeEditor.Top + Anchor.Y + 18;
  end;
  FCompletionHost.Visible := True;
  FCompletionHost.BringToFront;
  if FCompletionList.CanSetFocus then
    FCompletionList.SetFocus;
end;

procedure TMainForm.CommitCompletion;
var
  Chosen: string;
begin
  if not Assigned(FCompletionHost) or not FCompletionHost.Visible then
    Exit;
  if FCompletionList.ItemIndex < 0 then
    Exit;
  Chosen := FCompletionList.Items[FCompletionList.ItemIndex];
  if Length(Chosen) > Length(FCompletionPrefix) then
    FCodeEditor.TextInsertAtCarets(
      UnicodeString(Copy(Chosen, Length(FCompletionPrefix) + 1,
        Length(Chosen))), False, False, False);
  FCompletionDismiss := True;
end;

procedure TMainForm.RequestCompletion;
var
  Reason: string;
begin
  if not FController.LanguageAvailable(Reason) then
  begin
    FOutputMemo.Lines.Add(Reason);
    Exit;
  end;
  if FCodeEditor.Carets.Count = 0 then
    Exit;
  FCompletionPrefix := IdentifierPrefixAt(FCodeEditor);
  FController.RequestCompletion(FCodeEditor.Carets[0].PosY + 1,
    FCodeEditor.Carets[0].PosX + 1, FCompletionPrefix);
end;

procedure TMainForm.HandleCompletionKey(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (ssCtrl in Shift) and ((Key = VK_SPACE) or (Key = VK_J)) then
  begin
    Key := 0;
    RequestCompletion;
    Exit;
  end;
  if not Assigned(FCompletionHost) or not FCompletionHost.Visible then
    Exit;
  case Key of
    VK_ESCAPE:
      begin
        Key := 0;
        FCompletionDismiss := True;
      end;
    VK_UP:
      begin
        Key := 0;
        if FCompletionList.ItemIndex > 0 then
          FCompletionList.ItemIndex := FCompletionList.ItemIndex - 1;
      end;
    VK_DOWN:
      begin
        Key := 0;
        if FCompletionList.ItemIndex < FCompletionList.Items.Count - 1 then
          FCompletionList.ItemIndex := FCompletionList.ItemIndex + 1;
      end;
    VK_RETURN, VK_TAB:
      begin
        Key := 0;
        CommitCompletion;
      end;
  end;
end;

procedure TMainForm.RefreshOutline;
var
  Reason: string;
begin
  if not Assigned(FOutlineView) then
    Exit;
  if FController.LanguageAvailable(Reason) then
    FOutlineView.Render(FController.Outline)
  else
    FOutlineView.RenderUnavailable(Reason);
end;

procedure TMainForm.HandleOutlineActivate(Sender: TObject);
var
  Line: Integer;
begin
  if not Assigned(FOutlineView) then
    Exit;
  Line := FOutlineView.LineForRow(FOutlineMemo.CaretLine);
  if Line > 0 then
    FController.NavigateTo(Line, 1);
end;

procedure TMainForm.AfterProjectOpened(const APath: string);
begin
  AdoptWorkspaceFor(APath);
  FSettings.NoteRecentFile(ExpandFileName(APath));
  FSettings.Save;
  RefreshRecentFiles;
  ShowStartCenter(False);
end;

procedure TMainForm.AfterDocumentOpened(const APath: string);
begin
  AdoptWorkspaceFor(APath);
  FSettings.NoteRecentFile(ExpandFileName(APath));
  FSettings.Save;
  RefreshRecentFiles;
  if Assigned(FSession) then
  begin
    FSession.Capture(FController.Documents);
    FSession.Save;
  end;
  ShowStartCenter(False);
end;

procedure TMainForm.RefreshDocumentStrip;
var
  Button: TTyButton;
  ButtonCaption: string;
  I, Slot: Integer;
begin
  while Length(FDocumentButtons) < FController.Documents.Count do
  begin
    Slot := Length(FDocumentButtons);
    Button := TTyButton.Create(Self);
    Button.Name := 'DocumentButton' + IntToStr(Slot);
    Button.Caption := '';
    Button.Parent := FDocumentStrip;
    Button.SetBounds(8 + Slot * 148, 3, 144, 24);
    Button.Tag := Slot;
    Button.OnClick := @HandleDocumentButtonClick;
    SetLength(FDocumentButtons, Slot + 1);
    FDocumentButtons[Slot] := Button;
  end;
  for I := 0 to High(FDocumentButtons) do
  begin
    if I >= FController.Documents.Count then
    begin
      FDocumentButtons[I].Visible := False;
      Continue;
    end;
    ButtonCaption := ExtractFileName(FController.Documents[I].Path);
    if FController.Documents[I].Modified then
      ButtonCaption := '*' + ButtonCaption;
    FDocumentButtons[I].Caption := ButtonCaption;
    FDocumentButtons[I].Visible := True;
  end;
  FDocumentStrip.Visible := FController.Documents.Count > 0;
end;

procedure TMainForm.AdoptWorkspaceFor(const APath: string);
var
  Dropped: TStringList;
begin
  if FWorkspace.IsOpen then
    Exit;
  if not FWorkspace.OpenForFile(APath) then
    Exit;
  FToolchains.WorkspaceId := FWorkspace.Id;
  FSession := TTySession.Create(FWorkspace.StateDirectory);
  FSession.Load;
  FJournal := TTyJournal.Create(FWorkspace.StateDirectory);
  Dropped := TStringList.Create;
  try
    FSession.Restore(FController.Documents, Dropped);
  finally
    Dropped.Free;
  end;
  FController.ActivateDocument(FController.Documents.ActiveIndex);
  RefreshRecovery;
end;

procedure TMainForm.RefreshRecentFiles;
var
  Recent: TStringList;
begin
  Recent := FSettings.RecentFiles;
  try
    if Recent.Count = 0 then
      FStartCenterModel.SetRecentFiles(0, '')
    else
      FStartCenterModel.SetRecentFiles(Recent.Count,
        ExtractFileName(Recent[0]));
  finally
    Recent.Free;
  end;
end;

procedure TMainForm.RefreshRecovery;
var
  I: Integer;
  Pending: Integer;
begin
  if not FWorkspace.IsOpen then
  begin
    FRecoveryHost.Visible := False;
    Exit;
  end;
  FRecoveryModel.Scan(FWorkspace.StateDirectory, FWorkspace.Id);
  Pending := 0;
  for I := 0 to FRecoveryModel.RowCount - 1 do
    if FRecoveryModel[I].NeedsAction then
      Inc(Pending);
  FStartCenterModel.SetRecoveryCount(Pending);
  FRecoveryHost.Visible := (Pending > 0) and not FRecoveryDismissed;
  if FRecoveryHost.Visible then
    FRecoveryView.Render(FRecoveryModel.RowsArray);
end;

procedure TMainForm.HandleRecoverClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := 0;
  while Index < FRecoveryModel.RowCount do
    if not FRecoveryModel.Recover(Index, FController.Documents) then
      Inc(Index);
  FController.ActivateDocument(FController.Documents.ActiveIndex);
  RefreshDocumentStrip;
  RefreshCommandState;
  FRecoveryPending := True;
end;

procedure TMainForm.HandleDiscardRecoveryClick(Sender: TObject);
var
  Index: Integer;
begin
  Index := 0;
  while Index < FRecoveryModel.RowCount do
    if not FRecoveryModel.Discard(Index) then
      Inc(Index);
  FRecoveryPending := True;
end;

procedure TMainForm.HandleDismissRecoveryClick(Sender: TObject);
begin
  FRecoveryDismissed := True;
  FRecoveryPending := True;
end;

procedure TMainForm.HandleFindClick(Sender: TObject);
begin
  FFindBar.Visible := not FFindBar.Visible;
  if FFindBar.Visible and FFindEdit.CanSetFocus then
    FFindEdit.SetFocus;
end;

procedure TMainForm.HandleFindNextClick(Sender: TObject);
var
  Match: TTyFindMatch;
  Needle: string;
begin
  if not Assigned(FController.Document) then
    Exit;
  Needle := FFindEdit.Text;
  if Needle = '' then
    Exit;
  if (Needle <> FFindNeedle) or
    (FController.Document.Path <> FFindPath) then
  begin
    FFindNeedle := Needle;
    FFindPath := FController.Document.Path;
    FFindLine := 1;
    FFindColumn := 1;
  end;
  FFinder.Text := FController.Document.Text;
  if not FFinder.FindNext(UnicodeString(Needle), [], FFindLine, FFindColumn,
    Match) then
    Exit;
  FFindLine := Match.Line;
  FFindColumn := Match.Column + 1;
  FController.NavigateTo(Match.Line, Match.Column);
  if FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.HandleDocumentButtonClick(Sender: TObject);
begin
  if not (Sender is TTyButton) then
    Exit;
  FController.ActivateDocument(TTyButton(Sender).Tag);
  RefreshDocumentStrip;
  RefreshCommandState;
end;

procedure TMainForm.ShowStartCenter(AVisible: Boolean);
begin
  FStartCenterHost.Visible := AVisible;
end;

procedure TMainForm.RefreshStartCenter;
begin
  if FStartCenterRevision = FStartCenterModel.Revision then
    Exit;
  FStartCenterRevision := FStartCenterModel.Revision;
  FStartCenterModel.Render(FStartCenterView);
end;

procedure TMainForm.HandleStartCenterClick(Sender: TObject);
begin
  ShowStartCenter(not FStartCenterHost.Visible);
  RefreshCommandState;
end;

procedure TMainForm.HandleBindToolchainClick(Sender: TObject);
begin
  if FStartCenterModel.Registry.Count = 0 then
    Exit;
  FStartCenterModel.BindDefaultToolchain(
    FStartCenterModel.Registry[0].Id);
  RefreshStartCenter;
  RefreshCommandState;
end;

procedure TMainForm.HandleOpenClick(Sender: TObject);
begin
  OpenDocument;
end;

procedure TMainForm.HandleSaveClick(Sender: TObject);
begin
  FController.Save;
  RefreshCommandState;
end;

procedure TMainForm.HandleBuildClick(Sender: TObject);
begin
  FController.Build;
  RefreshCommandState;
end;

procedure TMainForm.HandleRunClick(Sender: TObject);
begin
  FController.Run;
  RefreshCommandState;
end;

procedure TMainForm.HandleStopClick(Sender: TObject);
begin
  FController.Stop;
  RefreshCommandState;
end;

procedure TMainForm.HandleOutputActivate(Sender: TObject);
begin
  if FController.NavigateDiagnostic(FOutputMemo.CaretLine) and
    FCodeEditor.CanSetFocus then
    FCodeEditor.SetFocus;
end;

procedure TMainForm.HandlePollTimer(Sender: TObject);
begin
  Poll;
end;

procedure TMainForm.Poll;
begin
  FController.Poll;
  FStartCenterModel.Poll;
  RefreshOutline;
  if FCompletionDismiss then
    HideCompletion
  else if FController.CompletionPending then
    ShowCompletion(FController.TakeCompletion);
  if Assigned(FJournal) and Assigned(FController.Document) then
  begin
    FJournal.NoteDocument(FController.Document);
    FJournal.Flush(GetTickCount64);
  end;
  if FRecoveryPending then
  begin
    FRecoveryPending := False;
    RefreshRecovery;
  end;
  RefreshStartCenter;
  RefreshDocumentStrip;
  RefreshCommandState;
end;

end.
