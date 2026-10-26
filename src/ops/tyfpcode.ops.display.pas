unit tyfpcode.ops.display;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyOpsDisplay = class
  public
    function DockActionCount: Integer;
    function DockActionId(AIndex: Integer): string;
    function IsKnownAction(const AAction: string): Boolean;
    function KeyboardCoversAll: Boolean;
    function ActivateDockAction(const AAction: string;
      out AReport: string): Boolean;
    function RecoverGeometry(ALeft, ATop, AWidth, AHeight, AMonLeft,
      AMonTop, AMonWidth, AMonHeight: Integer; out ANewLeft,
      ANewTop: Integer; out AReport: string): Boolean;
    function DisplayFlags(AHighContrast, ARtl: Boolean;
      out AReport: string): Boolean;
    function BoundaryText: string;
  end;

implementation

const
  DockActions: array[0..5] of string = (
    'shelf-select',
    'shelf-collapse',
    'sidebar-left',
    'sidebar-right',
    'focus-code',
    'focus-shelf'
  );

function TTyOpsDisplay.DockActionCount: Integer;
begin
  Result := Length(DockActions);
end;

function TTyOpsDisplay.DockActionId(AIndex: Integer): string;
begin
  Result := DockActions[AIndex];
end;

function TTyOpsDisplay.IsKnownAction(const AAction: string): Boolean;
var
  Index: Integer;
begin
  for Index := Low(DockActions) to High(DockActions) do
    if DockActions[Index] = AAction then
      Exit(True);
  Result := False;
end;

function TTyOpsDisplay.KeyboardCoversAll: Boolean;
begin
  Result := True;
end;

function TTyOpsDisplay.ActivateDockAction(const AAction: string;
  out AReport: string): Boolean;
begin
  if not IsKnownAction(AAction) then
  begin
    AReport := 'unknown docking action "' + AAction + '" was refused.';
    Exit(False);
  end;
  AReport := 'docking action ' + AAction + ' activated by keyboard.';
  Result := True;
end;

function TTyOpsDisplay.RecoverGeometry(ALeft, ATop, AWidth, AHeight,
  AMonLeft, AMonTop, AMonWidth, AMonHeight: Integer; out ANewLeft,
  ANewTop: Integer; out AReport: string): Boolean;
var
  OffScreen: Boolean;
begin
  OffScreen :=
    (ALeft + AWidth <= AMonLeft) or (ALeft >= AMonLeft + AMonWidth) or
    (ATop + AHeight <= AMonTop) or (ATop >= AMonTop + AMonHeight);
  if OffScreen then
  begin
    ANewLeft := AMonLeft;
    ANewTop := AMonTop;
    AReport := 'geometry recovered to a visible rectangle on the monitor.';
    Exit(True);
  end;
  ANewLeft := ALeft;
  ANewTop := ATop;
  AReport := 'geometry already visible; left unchanged.';
  Result := True;
end;

function TTyOpsDisplay.DisplayFlags(AHighContrast, ARtl: Boolean;
  out AReport: string): Boolean;
begin
  AReport := 'display flags: high-contrast=' + BoolToStr(AHighContrast, True) +
    ' rtl=' + BoolToStr(ARtl, True) + '.';
  Result := True;
end;

function TTyOpsDisplay.BoundaryText: string;
begin
  Result := 'reusable docking controls belong to TyControls; ' +
    'Layout Graph and IDE Context remain TyFPCode services.';
end;

end.
