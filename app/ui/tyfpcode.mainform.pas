unit tyfpcode.mainform;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, Controls, ExtCtrls, StdCtrls,
  tyControls.Form, tyControls.Panel, tyControls.Button,
  tyControls.Splitter, tyControls.StatusBar, tyControls.Memo,
  ATSynEdit,
  tyfpcode.app.controller;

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
    FCodeEditor: TATSynEdit;
    FOutputHost: TTyPanel;
    FOutputHeader: TTyPanel;
    FOutputMemo: TTyMemo;
    FOutputSplitter: TTySplitter;
    FStatusBar: TTyStatusBar;
    FPollTimer: TTimer;
    FController: TAppController;
    function CreateCommandButton(const ACaption: string; ALeft: Integer): TTyButton;
    procedure HandleBuildClick(Sender: TObject);
    procedure HandleOpenClick(Sender: TObject);
    procedure HandleOutputActivate(Sender: TObject);
    procedure HandlePollTimer(Sender: TObject);
    procedure HandleRunClick(Sender: TObject);
    procedure HandleSaveClick(Sender: TObject);
    procedure HandleStopClick(Sender: TObject);
    procedure RefreshCommandState;
  public
    destructor Destroy; override;
  end;

var
  MainForm: TMainForm;

implementation

uses
  SysUtils, Dialogs,
  tyfpcode.core.process, tyfpcode.core.version, tyfpcode.ui.editorview,
  tyfpcode.ui.outputview;

{$R *.lfm}

const
  PascalSourceFilter =
    'Pascal source (*.lpr;*.pas;*.pp)|*.lpr;*.pas;*.pp|All files (*.*)|*.*';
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
begin
  if Assigned(FPollTimer) then
    FPollTimer.Enabled := False;
  FController.Free;
  FController := nil;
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

  FCodeHost := TTyPanel.Create(Self);
  FCodeHost.Parent := Surface;
  FCodeHost.Align := alClient;

  FCodeHeader := TTyPanel.Create(Self);
  FCodeHeader.Parent := FCodeHost;
  FCodeHeader.Align := alTop;
  FCodeHeader.Height := 28;
  FCodeHeader.Caption := 'Code';
  FCodeHeader.Alignment := taLeftJustify;

  FCodeEditor := TATSynEdit.Create(Self);
  FCodeEditor.Parent := FCodeHost;
  FCodeEditor.Align := alClient;
  FCodeEditor.Font.Name := 'Consolas';
  FCodeEditor.Font.Size := 10;
  FCodeEditor.OptRulerVisible := False;
  FCodeEditor.OptWrapMode := TATEditorWrapMode.ModeOff;

  EditorView := TTyEditorView.Create(FCodeEditor);
  OutputView := TTyOutputView.Create(FOutputMemo);
  FController := TAppController.Create(EditorView, OutputView,
    TWorkbenchDialogs.Create(Self), TFpcToolchainSource.Create,
    TProcessSessionFactory.Create, ShortProductVersion);

  FOpenButton.OnClick := @HandleOpenClick;
  FSaveButton.OnClick := @HandleSaveClick;
  FBuildButton.OnClick := @HandleBuildClick;
  FRunButton.OnClick := @HandleRunClick;
  FStopButton.OnClick := @HandleStopClick;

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
  Status := FController.StatusText;
  if FStatusBar.SimpleText <> Status then
    FStatusBar.SimpleText := Status;
end;

procedure TMainForm.HandleOpenClick(Sender: TObject);
begin
  FController.OpenFile;
  RefreshCommandState;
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
  FController.Poll;
  RefreshCommandState;
end;

end.
