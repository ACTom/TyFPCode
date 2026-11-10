unit tyfpcode.ui.tabbody;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, tyfpcode.app.editortabs;

type
  ETyTabBodyError = class(Exception);

  ITyTabBody = interface
    ['{8B1D4E62-5A3C-4C79-9E10-2F6B7A3D5C84}']
    procedure ShowTab(const ATab: TTyEditorTab);
    procedure HideBody;
  end;

  TTyTabBodies = class
  private
    FBodies: array of ITyTabBody;
    FShown: Integer;
  public
    constructor Create;
    procedure Register(AKind: TTyEditorTabKind; const ABody: ITyTabBody);
    procedure Show(const ATab: TTyEditorTab);
    procedure HideAll;
  end;

implementation

resourcestring
  TabBodyNotRegistered = 'No body is registered for this tab kind.';

constructor TTyTabBodies.Create;
begin
  inherited Create;
  FShown := -1;
end;

procedure TTyTabBodies.Register(AKind: TTyEditorTabKind;
  const ABody: ITyTabBody);
begin
  if Ord(AKind) >= Length(FBodies) then
    SetLength(FBodies, Ord(AKind) + 1);
  FBodies[Ord(AKind)] := ABody;
end;

procedure TTyTabBodies.Show(const ATab: TTyEditorTab);
var
  Slot: Integer;
begin
  Slot := Ord(ATab.Kind);
  if (Slot >= Length(FBodies)) or not Assigned(FBodies[Slot]) then
    raise ETyTabBodyError.Create(TabBodyNotRegistered);
  if (FShown >= 0) and (FShown <> Slot) then
    FBodies[FShown].HideBody;
  FShown := Slot;
  FBodies[Slot].ShowTab(ATab);
end;

procedure TTyTabBodies.HideAll;
begin
  if FShown >= 0 then
    FBodies[FShown].HideBody;
  FShown := -1;
end;

end.
