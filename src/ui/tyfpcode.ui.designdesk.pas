unit tyfpcode.ui.designdesk;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, ExtCtrls, tyControls.Alert,
  tyfpcode.core.process, tyfpcode.app.designer, tyfpcode.ui.designcanvas,
  tyfpcode.ui.designicons, tyfpcode.ui.designmenu,
  tyfpcode.ui.menueditor, tyfpcode.ui.anchoreditor,
  tyfpcode.ui.changeclass,
  tyfpcode.ui.objectinspector, tyfpcode.ui.componentpalette;

type
  TTyDesignTrouble = (tdqNone, tdqPreparing, tdqDialog, tdqSilent,
    tdqRefused, tdqStopped, tdqReadOnly, tdqMessage);

  TTyDesignDesk = class
  private
    FAnchorEditor: TTyAnchorEditorFrame;
    FAnchorsWanted: Boolean;
    FChangeClass: TTyChangeClassFrame;
    FCanvas: TTyDesignCanvasFrame;
    FDesigner: TTyDesigner;
    FFormTitle: string;
    FIcons: TTyDesignIcons;
    FInspector: TTyObjectInspectorFrame;
    FLoadStarted: QWord;
    FMenu: TTyDesignMenu;
    FMenuEditor: TTyMenuEditorFrame;
    FMessageShown: Boolean;
    FOnEditText: TNotifyEvent;
    FOnPackages: TNotifyEvent;
    FPalette: TTyComponentPaletteFrame;
    FTimer: TTimer;
    FTrouble: TTyDesignTrouble;
    FTroubleText: string;
    function CurrentTrouble(out AText: string): TTyDesignTrouble;
    procedure HandleAnchors(Sender: TObject);
    procedure HandleChangeClass(Sender: TObject);
    procedure HandleClassClosed(Sender: TObject);
    procedure ShowAnchorEditor;
    procedure HandleAction(Sender: TObject; AAction: TTyAlertAction);
    procedure HandleAlertClose(Sender: TObject; var AllowClose: Boolean);
    procedure HandleCopied(Sender: TObject; const AText: string);
    procedure HandleEditText(Sender: TObject);
    procedure HandleParts(Sender: TObject; AParts: TTyDesignerParts);
    procedure HandleRequest(Sender: TObject);
    procedure HandleTimer(Sender: TObject);
    procedure ShowTrouble;
  public
    constructor Create(const AProcesses: ITyProcessFactory;
      const ADocuments: ITyDesignerDocuments; const AHostPath,
      ASessionId: string; ACanvas: TTyDesignCanvasFrame;
      AInspector: TTyObjectInspectorFrame;
      APalette: TTyComponentPaletteFrame);
    destructor Destroy; override;
    procedure Open(const ALfmPath, AUnitPath: string);
    procedure Poll;
    procedure Warm;
    function HandleKey(AKey: Word; AShift: TShiftState): Boolean;
    property Designer: TTyDesigner read FDesigner;
    property Icons: TTyDesignIcons read FIcons;
    property Menu: TTyDesignMenu read FMenu;
    procedure ToggleAnchorEditor;
    property AnchorEditor: TTyAnchorEditorFrame read FAnchorEditor;
    property ChangeClass: TTyChangeClassFrame read FChangeClass;
    property MenuEditor: TTyMenuEditorFrame read FMenuEditor;
    property Trouble: TTyDesignTrouble read FTrouble;
    property OnEditText: TNotifyEvent read FOnEditText write FOnEditText;
    property OnPackages: TNotifyEvent read FOnPackages write FOnPackages;
  end;

resourcestring
  DeskPreparing = 'Preparing the design of %s...';
  DeskDialogOpen =
    'An editor of the designer is open in its own window.';
  DeskSilent = 'The designer has not answered for %d seconds.';
  DeskMissingClass =
    'No package of the designer registers the class %s. The form is not ' +
    'changed; its text can be edited.';
  DeskActionRaise = 'Show It';
  DeskActionRestart = 'Restart the Designer';
  DeskActionText = 'Edit as Text';
  DeskActionPackages = 'Designer Packages...';

implementation

uses
  Windows, Clipbrd, LCLType;

const
  AnswerIntervalMs = 10;
  PreparingAfterMs = 400;
  DialogAfterMs = 700;
  SilentAfterMs = 8000;
  RaiseTag = 1;
  RestartTag = 2;
  TextTag = 3;
  PackagesTag = 4;

function AllowSetForegroundWindow(AProcessId: DWORD): BOOL; stdcall;
  external 'user32.dll' name 'AllowSetForegroundWindow';

constructor TTyDesignDesk.Create(const AProcesses: ITyProcessFactory;
  const ADocuments: ITyDesignerDocuments; const AHostPath,
  ASessionId: string; ACanvas: TTyDesignCanvasFrame;
  AInspector: TTyObjectInspectorFrame; APalette: TTyComponentPaletteFrame);
begin
  inherited Create;
  FCanvas := ACanvas;
  FInspector := AInspector;
  FPalette := APalette;
  FIcons := TTyDesignIcons.Create;
  FDesigner := TTyDesigner.Create(AProcesses, ADocuments, AHostPath,
    ASessionId);
  FDesigner.OnParts := @HandleParts;
  FDesigner.OnCopied := @HandleCopied;
  FDesigner.Client.OnRequest := @HandleRequest;
  FTimer := TTimer.Create(nil);
  FTimer.Enabled := False;
  FTimer.Interval := AnswerIntervalMs;
  FTimer.OnTimer := @HandleTimer;
  FMenu := TTyDesignMenu.Create(FDesigner, FCanvas);
  FMenu.OnViewText := @HandleEditText;
  FMenu.Attach(FCanvas.ComponentMenu);
  FCanvas.Bind(FDesigner, FIcons);
  FCanvas.OnCommandKey := @HandleKey;
  FCanvas.StateAlert.OnAction := @HandleAction;
  FCanvas.StateAlert.OnClose := @HandleAlertClose;
  FInspector.Bind(FDesigner, FIcons);
  FInspector.TreeMenu := FCanvas.ComponentMenu;
  FInspector.OnCommandKey := @HandleKey;
  FPalette.Bind(FDesigner, FIcons, FCanvas);
  FMenuEditor := TTyMenuEditorFrame.Create(FCanvas);
  FMenuEditor.Name := 'MenuEditor';
  FMenuEditor.Visible := False;
  FMenuEditor.Parent := FCanvas;
  FMenuEditor.Align := alBottom;
  FMenuEditor.Bind(FDesigner);
  FAnchorEditor := TTyAnchorEditorFrame.Create(FCanvas);
  FAnchorEditor.Name := 'AnchorEditor';
  FAnchorEditor.Visible := False;
  FAnchorEditor.Parent := FCanvas;
  FAnchorEditor.Align := alBottom;
  FAnchorEditor.Bind(FDesigner);
  FAnchorEditor.OnClose := @HandleAnchors;
  FChangeClass := TTyChangeClassFrame.Create(FCanvas);
  FChangeClass.Name := 'ChangeClass';
  FChangeClass.Visible := False;
  FChangeClass.Parent := FCanvas;
  FChangeClass.Align := alBottom;
  FChangeClass.Bind(FDesigner);
  FChangeClass.OnClose := @HandleClassClosed;
  FMenu.OnAnchors := @HandleAnchors;
  FMenu.OnChangeClass := @HandleChangeClass;
end;

destructor TTyDesignDesk.Destroy;
begin
  FTimer.Free;
  FCanvas.Unbind;
  FInspector.Unbind;
  FPalette.Unbind;
  FMenuEditor.Free;
  FAnchorEditor.Free;
  FChangeClass.Free;
  FMenu.Free;
  FDesigner.Free;
  FIcons.Free;
  inherited Destroy;
end;

procedure TTyDesignDesk.Open(const ALfmPath, AUnitPath: string);
begin
  FFormTitle := ChangeFileExt(ExtractFileName(ALfmPath), '');
  if not SameFileName(FDesigner.LfmPath, ALfmPath) then
  begin
    FLoadStarted := GetTickCount64;
    FMessageShown := False;
    FCanvas.Clear;
  end;
  FDesigner.Open(ALfmPath, AUnitPath);
  FDesigner.FlushParts;
  ShowTrouble;
end;

procedure TTyDesignDesk.Warm;
begin
  FDesigner.Warm;
end;

procedure TTyDesignDesk.Poll;
begin
  FDesigner.Poll;
  ShowTrouble;
end;

procedure TTyDesignDesk.HandleRequest(Sender: TObject);
begin
  if FDesigner.OpensDialog then
    AllowSetForegroundWindow(FDesigner.Client.HostProcessId);
  FTimer.Enabled := True;
end;

procedure TTyDesignDesk.HandleTimer(Sender: TObject);
begin
  Poll;
  FTimer.Enabled := FDesigner.Client.PendingCount > 0;
end;

procedure TTyDesignDesk.HandleParts(Sender: TObject;
  AParts: TTyDesignerParts);
begin
  if tdpCatalog in AParts then
    FIcons.Load(FDesigner.Catalog);
  if tdpMessage in AParts then
    FMessageShown := FDesigner.Message <> '';
  if tdpState in AParts then
    if FDesigner.State = tdsLoading then
      FLoadStarted := GetTickCount64;
  FCanvas.ShowParts(AParts);
  FInspector.ShowParts(AParts);
  FPalette.ShowParts(AParts);
  FMenuEditor.ShowParts(AParts);
  ShowAnchorEditor;
  FAnchorEditor.ShowParts(AParts);
  FChangeClass.ShowParts(AParts);
  ShowTrouble;
end;

procedure TTyDesignDesk.ShowAnchorEditor;
var
  Wanted: Boolean;
begin
  Wanted := FAnchorsWanted and (FDesigner.State = tdsReady) and
    not FMenuEditor.Visible;
  if Wanted = FAnchorEditor.Visible then
    Exit;
  FAnchorEditor.Visible := Wanted;
  FAnchorEditor.ShowParts([tdpScene]);
end;

procedure TTyDesignDesk.ToggleAnchorEditor;
begin
  FAnchorsWanted := not FAnchorsWanted;
  FMenu.AnchorsShown := FAnchorsWanted;
  ShowAnchorEditor;
end;

procedure TTyDesignDesk.HandleAnchors(Sender: TObject);
begin
  ToggleAnchorEditor;
end;

procedure TTyDesignDesk.HandleChangeClass(Sender: TObject);
begin
  FChangeClass.Offer;
  FChangeClass.Visible := True;
end;

procedure TTyDesignDesk.HandleClassClosed(Sender: TObject);
begin
  FChangeClass.Visible := False;
end;

function TTyDesignDesk.CurrentTrouble(out AText: string): TTyDesignTrouble;
begin
  AText := '';
  Result := tdqNone;
  case FDesigner.State of
    tdsClosed: Exit;
    tdsStopped:
      begin
        AText := FDesigner.Reason;
        Exit(tdqStopped);
      end;
    tdsRefused:
      begin
        AText := FDesigner.Reason;
        if FDesigner.MissingClass <> '' then
          AText := Format(DeskMissingClass, [FDesigner.MissingClass]);
        Exit(tdqRefused);
      end;
    tdsLoading:
      begin
        if FMessageShown then
        begin
          AText := FDesigner.Message;
          Exit(tdqMessage);
        end;
        if GetTickCount64 < FLoadStarted + PreparingAfterMs then
          Exit(FTrouble);
        AText := Format(DeskPreparing, [FFormTitle]);
        Exit(tdqPreparing);
      end;
  end;
  if FDesigner.Waiting and FDesigner.OpensDialog and
    (FDesigner.WaitedMs > DialogAfterMs) then
  begin
    AText := DeskDialogOpen;
    Exit(tdqDialog);
  end;
  if FDesigner.Waiting and not FDesigner.OpensDialog and
    (FDesigner.WaitedMs > SilentAfterMs) then
  begin
    AText := Format(DeskSilent, [FDesigner.WaitedMs div 1000]);
    Exit(tdqSilent);
  end;
  if FMessageShown then
  begin
    AText := FDesigner.Message;
    Exit(tdqMessage);
  end;
  if FDesigner.ReadOnlyReason <> '' then
  begin
    AText := FDesigner.ReadOnlyReason;
    Exit(tdqReadOnly);
  end;
end;

procedure TTyDesignDesk.ShowTrouble;
const
  Looks: array[TTyDesignTrouble] of TTyAlertType = (atInfo, atInfo, atInfo,
    atWarning, atError, atError, atInfo, atWarning);
var
  Text: string;
  Trouble_: TTyDesignTrouble;

  procedure Offer(const ACaption: string; ATag: Integer);
  var
    Action: TTyAlertAction;
  begin
    Action := FCanvas.StateAlert.Actions.Add;
    Action.Caption := ACaption;
    Action.Tag := ATag;
  end;

begin
  Trouble_ := CurrentTrouble(Text);
  if (Trouble_ = FTrouble) and ((Text = FTroubleText) or
    (Trouble_ = tdqNone)) then
    Exit;
  if (Trouble_ = tdqPreparing) and FCanvas.HasPicture then
    Exit;
  FTrouble := Trouble_;
  FTroubleText := Text;
  case Trouble_ of
    tdqNone: FCanvas.HideState;
    tdqPreparing: FCanvas.ShowPreparing(Text);
  else
    FCanvas.StateAlert.Actions.Clear;
    case Trouble_ of
      tdqDialog: Offer(DeskActionRaise, RaiseTag);
      tdqSilent: Offer(DeskActionRestart, RestartTag);
      tdqRefused:
        begin
          if (FDesigner.MissingClass <> '') and Assigned(FOnPackages) then
            Offer(DeskActionPackages, PackagesTag);
          Offer(DeskActionText, TextTag);
        end;
      tdqStopped:
        begin
          Offer(DeskActionRestart, RestartTag);
          Offer(DeskActionText, TextTag);
        end;
    end;
    FCanvas.StateAlert.Closable := Trouble_ = tdqMessage;
    FCanvas.ShowState(Text, Looks[Trouble_]);
  end;
end;

procedure TTyDesignDesk.HandleAction(Sender: TObject;
  AAction: TTyAlertAction);
begin
  case AAction.Tag of
    RaiseTag:
      begin
        AllowSetForegroundWindow(FDesigner.Client.HostProcessId);
        FDesigner.RaiseDialog;
      end;
    RestartTag: FDesigner.Restart(False);
    TextTag: HandleEditText(Self);
    PackagesTag: FOnPackages(Self);
  end;
end;

procedure TTyDesignDesk.HandleAlertClose(Sender: TObject;
  var AllowClose: Boolean);
begin
  AllowClose := False;
  FMessageShown := False;
end;

procedure TTyDesignDesk.HandleEditText(Sender: TObject);
begin
  if Assigned(FOnEditText) then
    FOnEditText(Self);
end;

procedure TTyDesignDesk.HandleCopied(Sender: TObject; const AText: string);
begin
  Clipboard.AsText := AText;
end;

function TTyDesignDesk.HandleKey(AKey: Word; AShift: TShiftState): Boolean;
var
  Command: TTyDesignMenuCommand;
begin
  Result := True;
  if FDesigner.State <> tdsReady then
    Exit(False);
  if (AKey = VK_Z) and (AShift = [ssCtrl]) then
    Command := tdmUndo
  else if ((AKey = VK_Z) and (AShift = [ssCtrl, ssShift])) or
    ((AKey = VK_Y) and (AShift = [ssCtrl])) then
    Command := tdmRedo
  else if ((AKey = VK_X) and (AShift = [ssCtrl])) or
    ((AKey = VK_DELETE) and (AShift = [ssShift])) then
    Command := tdmCut
  else if (AKey in [VK_C, VK_INSERT]) and (AShift = [ssCtrl]) then
    Command := tdmCopy
  else if ((AKey = VK_V) and (AShift = [ssCtrl])) or
    ((AKey = VK_INSERT) and (AShift = [ssShift])) then
    Command := tdmPaste
  else if (AKey = VK_DELETE) and (AShift = []) then
    Command := tdmDelete
  else if (AKey = VK_A) and (AShift = [ssCtrl]) then
    Command := tdmSelectAll
  else
    Exit(False);
  FMenu.Run(Command);
end;

end.
