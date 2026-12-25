unit tyfpcode.ui.quickpickframe;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, tyControls.Edit, tyControls.ListView,
  tyfpcode.core.listsurface, tyfpcode.ui.listsurface, tyfpcode.app.quickpick,
  tyfpcode.ui.quickpickview, tyControls.Frame;

type
  TTyQuickPickFrame = class(TTyFrame)
    QueryEdit: TTyEdit;
    ResultsList: TTyListView;
  private
    FOnCloseRequest: TNotifyEvent;
    FOnInvokeRequest: TNotifyEvent;
    FOnQueryChange: TNotifyEvent;
    FOther: Boolean;
    FPreparing: Boolean;
    FSurface: TTyListViewSurface;
    FSurfaceRef: ITyListSurface;
    FView: TTyQuickPickView;
    procedure HandleQueryChange(Sender: TObject);
    procedure HandleQueryKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure HandleRowActivate(ARow: TTyListRowId);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Prepare(AList: TTyQuickPickList);
    property Surface: ITyListSurface read FSurfaceRef;
    property View: TTyQuickPickView read FView;
    property OtherChosen: Boolean read FOther;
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
  QuickPickGoToLineHint = 'Line, or line:column';
  QuickPickEncodingHint = 'Reopen or save the file with an encoding';
  QuickPickLineEndingHint = 'Select how the lines of the file end';
  QuickPickSymbolsHint = 'Search the symbols of the workspace';
  QuickPickBranchesHint = 'Switch to a branch, or name a new one';
  QuickPickUnitsHint =
    'A unit, or a name it declares. Ctrl+Enter takes the other section';

function QuickPickTextHint(AList: TTyQuickPickList): string;
begin
  case AList of
    qplCommands: Result := QuickPickCommandsHint;
    qplQuickOpen: Result := QuickPickQuickOpenHint;
    qplBuildContext: Result := QuickPickBuildContextHint;
    qplLaunch: Result := QuickPickLaunchHint;
    qplToolchain: Result := QuickPickToolchainHint;
    qplOperations: Result := QuickPickOperationsHint;
    qplGoToLine: Result := QuickPickGoToLineHint;
    qplEncoding: Result := QuickPickEncodingHint;
    qplLineEnding: Result := QuickPickLineEndingHint;
    qplSymbols: Result := QuickPickSymbolsHint;
    qplUnits: Result := QuickPickUnitsHint;
    qplBranches: Result := QuickPickBranchesHint;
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
  FOther := False;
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
  FOther := (Key = VK_RETURN) and (Shift = [ssCtrl]);
  if (Shift <> []) and not FOther then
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

procedure TTyQuickPickFrame.HandleRowActivate(ARow: TTyListRowId);
begin
  FSurfaceRef.SelectRow(ARow);
  if Assigned(FOnInvokeRequest) then
    FOnInvokeRequest(Self);
end;

end.
