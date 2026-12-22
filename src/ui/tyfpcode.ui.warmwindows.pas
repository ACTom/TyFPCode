unit tyfpcode.ui.warmwindows;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, tyControls.Popover;

const
  WarmQuietMs = 700;
  WarmPauseMs = 100;
  WarmLongestStepMs = 150;

type
  TTyReadyPopover = class(TTyPopover)
  private
    FHome: TWinControl;
    function HoldsContent: Boolean;
    procedure OpenWindowUnseen;
  public
    procedure Prepare;
    procedure ReturnContent;
    property PopupWindow;
  end;

  TTyWindowWarmer = class
  private
    FDone: Boolean;
    FLongestStepMs: Integer;
    FNextAt: QWord;
    FPopovers: TFPList;
    FRoot: TWinControl;
    function BuildNext: Boolean;
  public
    constructor Create(ARoot: TWinControl);
    destructor Destroy; override;
    procedure AddPopover(APopover: TTyReadyPopover);
    procedure NoteInput(ANow: QWord);
    function Step(ANow: QWord): Boolean;
    property Done: Boolean read FDone;
    property LongestStepMs: Integer read FLongestStepMs write FLongestStepMs;
  end;

implementation

uses
  SysUtils, Forms;

function TTyReadyPopover.HoldsContent: Boolean;
begin
  Result := Assigned(PopupWindow) and (Content.Parent = PopupWindow);
end;

procedure TTyReadyPopover.OpenWindowUnseen;
var
  Hidden, Shown: TNotifyEvent;
begin
  Shown := OnShow;
  Hidden := OnHide;
  OnShow := nil;
  OnHide := nil;
  try
    BeginShowing(Rect(0, 0, 0, 0), Screen.WorkAreaRect,
      Screen.PixelsPerInch);
    Hide;
  finally
    OnShow := Shown;
    OnHide := Hidden;
  end;
end;

procedure TTyReadyPopover.Prepare;
var
  Window: TCustomForm;
begin
  if Showing or not Assigned(Content) then
    Exit;
  Window := GetParentForm(Content);
  if not Assigned(Window) then
    Exit;
  if not Assigned(PopupWindow) then
    OpenWindowUnseen;
  if HoldsContent or
    (Window.PixelsPerInch <> PopupWindow.PixelsPerInch) then
    Exit;
  FHome := Content.Parent;
  Content.Parent := PopupWindow;
end;

procedure TTyReadyPopover.ReturnContent;
begin
  if Showing or not Assigned(Content) or not HoldsContent then
    Exit;
  Content.Parent := FHome;
end;

function NextWithoutWindow(AControl: TWinControl): TWinControl;
var
  Index: Integer;
begin
  if not AControl.HandleAllocated then
    Exit(AControl);
  for Index := 0 to AControl.ControlCount - 1 do
    if (AControl.Controls[Index] is TWinControl) and
      not (AControl.Controls[Index] is TCustomForm) then
    begin
      Result := NextWithoutWindow(TWinControl(AControl.Controls[Index]));
      if Assigned(Result) then
        Exit;
    end;
  Result := nil;
end;

constructor TTyWindowWarmer.Create(ARoot: TWinControl);
begin
  inherited Create;
  FPopovers := TFPList.Create;
  FRoot := ARoot;
  FLongestStepMs := WarmLongestStepMs;
end;

destructor TTyWindowWarmer.Destroy;
begin
  FPopovers.Free;
  inherited Destroy;
end;

procedure TTyWindowWarmer.AddPopover(APopover: TTyReadyPopover);
begin
  FPopovers.Add(APopover);
end;

procedure TTyWindowWarmer.NoteInput(ANow: QWord);
begin
  FNextAt := ANow + WarmQuietMs;
end;

function TTyWindowWarmer.BuildNext: Boolean;
var
  Index: Integer;
  Next: TWinControl;
  Popover: TTyReadyPopover;
begin
  Next := nil;
  for Index := 0 to FPopovers.Count - 1 do
  begin
    Popover := TTyReadyPopover(FPopovers[Index]);
    Popover.Prepare;
    if Popover.HoldsContent then
      Next := NextWithoutWindow(Popover.PopupWindow);
    if Assigned(Next) then
      Break;
  end;
  if not Assigned(Next) then
    Next := NextWithoutWindow(FRoot);
  Result := Assigned(Next);
  if Result then
    Next.HandleNeeded;
end;

function TTyWindowWarmer.Step(ANow: QWord): Boolean;
var
  Began: QWord;
begin
  Result := False;
  if FDone or not FRoot.IsVisible or not FRoot.HandleAllocated then
    Exit;
  if FNextAt = 0 then
    NoteInput(ANow);
  if ANow < FNextAt then
    Exit;
  Began := GetTickCount64;
  Result := BuildNext;
  FDone := not Result or (GetTickCount64 - Began >= FLongestStepMs);
  FNextAt := ANow + WarmPauseMs;
end;

end.
