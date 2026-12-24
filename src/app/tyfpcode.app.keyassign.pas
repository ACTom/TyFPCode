unit tyfpcode.app.keyassign;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, tyfpcode.app.commands, tyfpcode.app.keybindings,
  tyfpcode.core.settings;

type
  TTyKeyAssignments = class
  private
    FKeys: TTyKeybindingRegistry;
    FSettings: TTyUserSettings;
    procedure Apply(const ASpec: TTyCommandSpec);
    function SpecOf(const AId: string): TTyCommandSpec;
    procedure Write(const AId, AChord: string);
  public
    constructor Create(AKeys: TTyKeybindingRegistry;
      ASettings: TTyUserSettings);
    procedure Load;
    function Assign(const AId, AChord: string): Boolean;
    procedure Remove(const AId: string);
    procedure Reset(const AId: string);
    procedure ResetAll;
    function Snapshot: TStringArray;
    procedure PutBack(const AKept: TStringArray);
    function IsChanged(const AId: string): Boolean;
    function Rivals(const AId, AChord: string): TStringArray;
  end;

implementation

uses
  tyfpcode.app.keychords;

const
  KeySettingPrefix = 'keys.';
  KeyTakenAway = 'none';

constructor TTyKeyAssignments.Create(AKeys: TTyKeybindingRegistry;
  ASettings: TTyUserSettings);
begin
  inherited Create;
  FKeys := AKeys;
  FSettings := ASettings;
end;

function TTyKeyAssignments.SpecOf(const AId: string): TTyCommandSpec;
begin
  for Result in WorkbenchCommands do
    if Result.Id = AId then
      Exit;
  Result := Default(TTyCommandSpec);
end;

procedure TTyKeyAssignments.Apply(const ASpec: TTyCommandSpec);
var
  Kept: string;
begin
  FKeys.Forget(ASpec.Id, KeySourceUser);
  Kept := FSettings.Values[KeySettingPrefix + ASpec.Id];
  if (Kept <> KeyTakenAway) and not IsCommandChord(Kept) then
    Exit;
  if Kept = KeyTakenAway then
    Kept := '';
  FKeys.RegisterBinding(ASpec.Id, Kept, ASpec.Place, '', KeyPriorityUser,
    KeySourceUser);
end;

procedure TTyKeyAssignments.Load;
var
  Spec: TTyCommandSpec;
begin
  for Spec in WorkbenchCommands do
    Apply(Spec);
end;

procedure TTyKeyAssignments.Write(const AId, AChord: string);
begin
  FSettings.Values[KeySettingPrefix + AId] := AChord;
  Apply(SpecOf(AId));
end;

function TTyKeyAssignments.Assign(const AId, AChord: string): Boolean;
var
  Chord, Rival: string;
begin
  Chord := NormalChord(AChord);
  Result := IsCommandChord(Chord) and (SpecOf(AId).Id <> '');
  if not Result then
    Exit;
  for Rival in Rivals(AId, Chord) do
    if NormalChord(FSettings.Values[KeySettingPrefix + Rival]) = Chord then
      Write(Rival, '');
  if Chord = SpecOf(AId).Keys then
    Chord := '';
  Write(AId, Chord);
end;

procedure TTyKeyAssignments.Remove(const AId: string);
begin
  if SpecOf(AId).Keys = '' then
    Write(AId, '')
  else
    Write(AId, KeyTakenAway);
end;

procedure TTyKeyAssignments.Reset(const AId: string);
begin
  Write(AId, '');
end;

procedure TTyKeyAssignments.ResetAll;
var
  Spec: TTyCommandSpec;
begin
  for Spec in WorkbenchCommands do
    Write(Spec.Id, '');
end;

function TTyKeyAssignments.Snapshot: TStringArray;
var
  Spec: TTyCommandSpec;
begin
  Result := nil;
  for Spec in WorkbenchCommands do
    Result := Concat(Result, [FSettings.Values[KeySettingPrefix + Spec.Id]]);
end;

procedure TTyKeyAssignments.PutBack(const AKept: TStringArray);
var
  Index: Integer;
  Spec: TTyCommandSpec;
begin
  Index := 0;
  for Spec in WorkbenchCommands do
  begin
    if FSettings.Values[KeySettingPrefix + Spec.Id] <> AKept[Index] then
      Write(Spec.Id, AKept[Index]);
    Inc(Index);
  end;
end;

function TTyKeyAssignments.IsChanged(const AId: string): Boolean;
begin
  Result := FSettings.Values[KeySettingPrefix + AId] <> '';
end;

function TTyKeyAssignments.Rivals(const AId, AChord: string): TStringArray;
var
  Binding: TTyKeybinding;
  Chord, Place: string;
  Spec: TTyCommandSpec;
begin
  Result := nil;
  Chord := NormalChord(AChord);
  Place := SpecOf(AId).Place;
  if Chord = '' then
    Exit;
  for Spec in WorkbenchCommands do
  begin
    if (Spec.Id = AId) or ((Spec.Place <> '') and (Place <> '') and
      (Spec.Place <> Place)) then
      Continue;
    for Binding in FKeys.BindingsOf(Spec.Id) do
      if Binding.Chord = Chord then
      begin
        Result := Concat(Result, [Spec.Id]);
        Break;
      end;
  end;
end;

end.
