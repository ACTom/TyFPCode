unit tyfpcode.ui.warmwindows;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, tyControls.Popover;

const
  WarmQuietMs = 700;
  WarmPauseMs = 100;
  WarmRestShare = 2;

type
  TTyWindowWarmer = class
  private
    FDone: Boolean;
    FNextAt: QWord;
    FPopovers: TFPList;
    FRoot: TWinControl;
    function BuildNext: Boolean;
  public
    constructor Create(ARoot: TWinControl);
    destructor Destroy; override;
    procedure AddPopover(APopover: TTyPopover);
    procedure NoteInput(ANow: QWord);
    function Step(ANow: QWord): Boolean;
    property Done: Boolean read FDone;
  end;

implementation

uses
  Math, SysUtils, Forms;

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
end;

destructor TTyWindowWarmer.Destroy;
begin
  FPopovers.Free;
  inherited Destroy;
end;

procedure TTyWindowWarmer.AddPopover(APopover: TTyPopover);
begin
  FPopovers.Add(APopover);
end;

procedure TTyWindowWarmer.NoteInput(ANow: QWord);
begin
  FNextAt := ANow + WarmQuietMs;
end;

function TTyWindowWarmer.BuildNext: Boolean;
var
  Content, Next: TWinControl;
  Index: Integer;
begin
  Next := nil;
  for Index := 0 to FPopovers.Count - 1 do
  begin
    Content := TTyPopover(FPopovers[Index]).Content as TWinControl;
    if not Content.HandleAllocated then
    begin
      TTyPopover(FPopovers[Index]).Prepare;
      if Content.HandleAllocated then
        Exit(True);
    end
    else
      Next := NextWithoutWindow(Content);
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
  FDone := not Result;
  FNextAt := ANow + Max(WarmPauseMs,
    WarmRestShare * (GetTickCount64 - Began));
end;

end.
