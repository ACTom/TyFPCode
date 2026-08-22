unit tyfpcode.mainform;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, Controls,
  tyControls.Form, tyControls.Panel, tyControls.Button,
  tyControls.Splitter, tyControls.StatusBar,
  ATSynEdit,
  tyfpcode.ui.editorview;

type
  TMainForm = class(TTyForm)
    AppTitleBar: TTyTitleBar;
    Surface: TTyFormSurface;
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
    FEditorView: TTyEditorView;
    FOutputHost: TTyPanel;
    FOutputHeader: TTyPanel;
    FOutputEditor: TATSynEdit;
    FOutputSplitter: TTySplitter;
    FStatusBar: TTyStatusBar;
    function CreateCommandButton(const ACaption: string; ALeft: Integer): TTyButton;
  public
    destructor Destroy; override;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

destructor TMainForm.Destroy;
begin
  FEditorView.Free;
  FEditorView := nil;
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
begin
  FCommandBar := TTyPanel.Create(Self);
  FCommandBar.Parent := Surface;
  FCommandBar.Align := alTop;
  FCommandBar.Height := 44;

  FOpenButton := CreateCommandButton('Open', 12);
  FSaveButton := CreateCommandButton('Save', 104);
  FBuildButton := CreateCommandButton('Build', 196);
  FRunButton := CreateCommandButton('Run', 288);
  FStopButton := CreateCommandButton('Stop', 380);

  FStatusBar := TTyStatusBar.Create(Self);
  FStatusBar.Parent := Surface;
  FStatusBar.Align := alBottom;
  FStatusBar.SimplePanel := True;
  FStatusBar.SimpleText := 'Ready';

  FOutputHost := TTyPanel.Create(Self);
  FOutputHost.Parent := Surface;
  FOutputHost.Align := alBottom;
  FOutputHost.Height := 220;

  FOutputHeader := TTyPanel.Create(Self);
  FOutputHeader.Parent := FOutputHost;
  FOutputHeader.Align := alTop;
  FOutputHeader.Height := 28;
  FOutputHeader.Caption := 'Output / Problems';
  FOutputHeader.Alignment := taLeftJustify;

  FOutputEditor := TATSynEdit.Create(Self);
  FOutputEditor.Parent := FOutputHost;
  FOutputEditor.Align := alClient;
  FOutputEditor.Font.Name := 'Consolas';
  FOutputEditor.Font.Size := 10;
  FOutputEditor.ModeReadOnly := True;
  FOutputEditor.OptRulerVisible := False;
  FOutputEditor.OptWrapMode := TATEditorWrapMode.ModeOff;

  FOutputSplitter := TTySplitter.Create(Self);
  FOutputSplitter.Parent := Surface;
  FOutputSplitter.Align := alBottom;
  FOutputSplitter.Height := 5;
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
  FEditorView := TTyEditorView.Create(FCodeEditor);
end;

end.
