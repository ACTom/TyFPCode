unit tyfpcode.ui.quickpickframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, tyControls.Edit,
  tyControls.ListView, tyfpcode.core.listsurface, tyfpcode.ui.listsurface,
  tyfpcode.app.quickpick, tyfpcode.ui.quickpickview,
  tyControls.Types, tyControls.Base;

type
  TTyQuickPickFrame = class(TFrame, ITyThemedBackground)
    QueryEdit: TTyEdit;
    ResultsList: TTyListView;
  private
    FOnCloseRequest: TNotifyEvent;
    FOnInvokeRequest: TNotifyEvent;
    FOnQueryChange: TNotifyEvent;
    FPreparing: Boolean;
    FSurface: TTyListViewSurface;
    FSurfaceRef: ITyListSurface;
    FView: TTyQuickPickView;
    procedure HandleQueryChange(Sender: TObject);
    procedure HandleQueryKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleRowActivate(ARow: TTyListRowId);
    procedure HandleResultsMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  public
    function ThemedBgColor(out AColor: TTyColor): Boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Prepare(AList: TTyQuickPickList);
    property Surface: ITyListSurface read FSurfaceRef;
    property View: TTyQuickPickView read FView;
    property OnCloseRequest: TNotifyEvent read FOnCloseRequest
      write FOnCloseRequest;
    property OnInvokeRequest: TNotifyEvent read FOnInvokeRequest
      write FOnInvokeRequest;
    property OnQueryChange: TNotifyEvent read FOnQueryChange
      write FOnQueryChange;
  end;

const
  QuickPickPageRows = 11;

function QuickPickTextHint(AList: TTyQuickPickList): string;

implementation

uses
  LCLType;

{$R *.lfm}

resourcestring
  QuickPickCommandsHint = 'Search commands, files and symbols';
  QuickPickQuickOpenHint = 'Search files by name';
  QuickPickBuildContextHint = 'Select a project, build mode or target';
  QuickPickLaunchHint = 'Select the startup project or a launch profile';
  QuickPickToolchainHint = 'Select a toolchain';
  QuickPickOperationsHint = 'Select a running operation to cancel it';
  QuickPickKeybindingsHint = 'Search keybindings';

function QuickPickTextHint(AList: TTyQuickPickList): string;
begin
  case AList of
    qplCommands: Result := QuickPickCommandsHint;
    qplQuickOpen: Result := QuickPickQuickOpenHint;
    qplBuildContext: Result := QuickPickBuildContextHint;
    qplLaunch: Result := QuickPickLaunchHint;
    qplToolchain: Result := QuickPickToolchainHint;
    qplOperations: Result := QuickPickOperationsHint;
    qplKeybindings: Result := QuickPickKeybindingsHint;
  end;
end;

constructor TTyQuickPickFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSurface := TTyListViewSurface.Create(ResultsList);
  FSurfaceRef := FSurface;
  FSurface.OnRowActivate := @HandleRowActivate;
  FView := TTyQuickPickView.Create(FSurfaceRef);
  QueryEdit.OnChange := @HandleQueryChange;
  QueryEdit.OnKeyDown := @HandleQueryKeyDown;
  ResultsList.OnMouseUp := @HandleResultsMouseUp;
end;

destructor TTyQuickPickFrame.Destroy;
begin
  FView.Free;
  FView := nil;
  FSurface.Detach;
  FSurface := nil;
  FSurfaceRef := nil;
  inherited Destroy;
end;

procedure TTyQuickPickFrame.Prepare(AList: TTyQuickPickList);
begin
  FPreparing := True;
  try
    QueryEdit.Text := '';
  finally
    FPreparing := False;
  end;
  QueryEdit.TextHint := QuickPickTextHint(AList);
end;

procedure TTyQuickPickFrame.HandleQueryChange(Sender: TObject);
begin
  if FPreparing then
    Exit;
  if Assigned(FOnQueryChange) then
    FOnQueryChange(Self);
end;

procedure TTyQuickPickFrame.HandleQueryKeyDown(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_P) and (Shift = [ssCtrl, ssShift]) then
  begin
    Key := 0;
    if Assigned(FOnCloseRequest) then
      FOnCloseRequest(Self);
    Exit;
  end;
  if Shift <> [] then
    Exit;
  case Key of
    VK_UP:
      begin
        Key := 0;
        FSurfaceRef.MoveSelection(-1);
      end;
    VK_DOWN:
      begin
        Key := 0;
        FSurfaceRef.MoveSelection(1);
      end;
    VK_PRIOR:
      begin
        Key := 0;
        FSurfaceRef.MoveSelection(-QuickPickPageRows);
      end;
    VK_NEXT:
      begin
        Key := 0;
        FSurfaceRef.MoveSelection(QuickPickPageRows);
      end;
    VK_RETURN:
      begin
        Key := 0;
        if Assigned(FOnInvokeRequest) then
          FOnInvokeRequest(Self);
      end;
  end;
end;

procedure TTyQuickPickFrame.HandleResultsMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if QueryEdit.CanSetFocus then
    QueryEdit.SetFocus;
end;

procedure TTyQuickPickFrame.HandleRowActivate(ARow: TTyListRowId);
begin
  FSurfaceRef.SelectRow(ARow);
  if Assigned(FOnInvokeRequest) then
    FOnInvokeRequest(Self);
end;

function TTyQuickPickFrame.ThemedBgColor(out AColor: TTyColor): Boolean;
begin
  Result := TyResolveParentBg(Self, AColor);
end;

end.
