unit tyfpcode.ui.coveredpaint;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls;

procedure SkipCoveredPaintsIn(ARoot: TWinControl);

implementation

uses
  LCLIntf, LCLType, LMessages, Types, tyControls.FormSurface,
  tyControls.Frame, tyControls.Panel, tyControls.ToolWindows;

type
  TTyCoveredPaintGuard = class(TComponent)
  private
    FControl: TWinControl;
    FGuarded: TWndMethod;
    procedure HandleMessage(var AMessage: TLMessage);
  public
    constructor Create(AControl: TWinControl); reintroduce;
    destructor Destroy; override;
  end;

constructor TTyCoveredPaintGuard.Create(AControl: TWinControl);
begin
  inherited Create(AControl);
  FControl := AControl;
  FGuarded := AControl.WindowProc;
  AControl.WindowProc := @HandleMessage;
end;

destructor TTyCoveredPaintGuard.Destroy;
begin
  FControl.WindowProc := FGuarded;
  inherited Destroy;
end;

procedure TTyCoveredPaintGuard.HandleMessage(var AMessage: TLMessage);
var
  Shown: TRect;
begin
  if (AMessage.Msg = LM_PAINT) and (AMessage.WParam <> 0) and
    (GetClipBox(HDC(AMessage.WParam), @Shown) = NULLREGION) then
    Exit;
  FGuarded(AMessage);
end;

function IsGuarded(AControl: TWinControl): Boolean;
var
  Index: Integer;
begin
  for Index := 0 to AControl.ComponentCount - 1 do
    if AControl.Components[Index] is TTyCoveredPaintGuard then
      Exit(True);
  Result := False;
end;

function HoldsOtherControls(AControl: TWinControl): Boolean;
begin
  Result := (AControl is TTyCustomPanel) or (AControl is TTyFrame) or
    (AControl is TTyCustomFormSurface) or
    (AControl is TTyCustomToolWindow) or
    (AControl is TTyCustomToolWindowBar);
end;

procedure SkipCoveredPaintsIn(ARoot: TWinControl);
var
  Index: Integer;
begin
  if HoldsOtherControls(ARoot) and not IsGuarded(ARoot) then
    TTyCoveredPaintGuard.Create(ARoot);
  for Index := 0 to ARoot.ControlCount - 1 do
    if ARoot.Controls[Index] is TWinControl then
      SkipCoveredPaintsIn(TWinControl(ARoot.Controls[Index]));
end;

end.
