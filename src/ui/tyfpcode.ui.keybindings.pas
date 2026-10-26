unit tyfpcode.ui.keybindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.keybindings;

type
  ITyKeybindingSurface = interface
    procedure ClearChoices;
    procedure AppendChoice(const AText: string);
  end;

  TTyKeybindingView = class
  private
    FSurface: ITyKeybindingSurface;
  public
    constructor Create(const ASurface: ITyKeybindingSurface);
    destructor Destroy; override;
    procedure Render(const ARegistry: TTyKeybindingRegistry;
      const ACommandIds: array of string);
  end;

function KeybindingCommandRow(const ACommandId: string;
  const ABinding: TTyKeybinding; AHasBinding: Boolean): string;
function KeybindingConflictRow(const AConflict: TTyConflict): string;

implementation

function BindingChord(const ABinding: TTyKeybinding;
  AHasBinding: Boolean): string;
begin
  if AHasBinding then
    Result := ABinding.Chord
  else
    Result := 'unbound';
end;

function KeybindingCommandRow(const ACommandId: string;
  const ABinding: TTyKeybinding; AHasBinding: Boolean): string;
begin
  Result := BindingChord(ABinding, AHasBinding) + ' ' + ACommandId;
end;

function KeybindingConflictRow(const AConflict: TTyConflict): string;
begin
  Result := 'CONFLICT ' + AConflict.Chord + ': ' + AConflict.WinnerId +
    ' shadows ' + AConflict.LoserId;
end;

constructor TTyKeybindingView.Create(const ASurface: ITyKeybindingSurface);
begin
  inherited Create;
  FSurface := ASurface;
end;

destructor TTyKeybindingView.Destroy;
begin
  FSurface := nil;
  inherited Destroy;
end;

procedure TTyKeybindingView.Render(const ARegistry: TTyKeybindingRegistry;
  const ACommandIds: array of string);
var
  Binding: TTyKeybinding;
  Conflicts: TTyConflicts;
  HasBinding: Boolean;
  I: Integer;
begin
  FSurface.ClearChoices;
  for I := 0 to High(ACommandIds) do
  begin
    HasBinding := ARegistry.TryEffectiveBinding(ACommandIds[I], '', '',
      Binding);
    FSurface.AppendChoice(KeybindingCommandRow(ACommandIds[I], Binding,
      HasBinding));
  end;
  Conflicts := ARegistry.ListConflicts;
  for I := 0 to High(Conflicts) do
    FSurface.AppendChoice(KeybindingConflictRow(Conflicts[I]));
end;

end.
