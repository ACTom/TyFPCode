unit tyfpcode.ui.keybindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  tyfpcode.app.keybindings, tyfpcode.app.quickpick;

function KeybindingCommandRow(const ACommandId: string;
  const ABinding: TTyKeybinding; AHasBinding: Boolean): string;
function KeybindingConflictRow(const AConflict: TTyConflict): string;
function KeybindingPickItems(ARegistry: TTyKeybindingRegistry;
  const ACommandIds: array of string): TTyPickItems;

implementation

const
  KeybindingIcon = 'keyboard';
  KeybindingConflictIcon = 'triangle-alert';
  KeybindingConflictIdPrefix = 'conflict:';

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

function KeybindingPickItems(ARegistry: TTyKeybindingRegistry;
  const ACommandIds: array of string): TTyPickItems;
var
  Binding: TTyKeybinding;
  Conflicts: TTyConflicts;
  HasBinding: Boolean;
  Index: Integer;
  Row: Integer;
begin
  Conflicts := ARegistry.ListConflicts;
  Result := nil;
  SetLength(Result, Length(ACommandIds) + Length(Conflicts));
  Row := 0;
  for Index := 0 to High(ACommandIds) do
  begin
    HasBinding := ARegistry.TryEffectiveBinding(ACommandIds[Index], '', '',
      Binding);
    Result[Row] := Default(TTyPickItem);
    Result[Row].Id := ACommandIds[Index];
    Result[Row].Title := KeybindingCommandRow(ACommandIds[Index], Binding,
      HasBinding);
    Result[Row].Icon := KeybindingIcon;
    Result[Row].Enabled := True;
    Result[Row].Tag := Index;
    Inc(Row);
  end;
  for Index := 0 to High(Conflicts) do
  begin
    Result[Row] := Default(TTyPickItem);
    Result[Row].Id := KeybindingConflictIdPrefix + Conflicts[Index].Chord;
    Result[Row].Title := KeybindingConflictRow(Conflicts[Index]);
    Result[Row].Icon := KeybindingConflictIcon;
    Result[Row].Enabled := True;
    Result[Row].Tag := Index;
    Inc(Row);
  end;
end;

end.
