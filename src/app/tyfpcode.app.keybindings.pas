unit tyfpcode.app.keybindings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyKeybinding = record
    CommandId: string;
    Chord: string;
    WhenClause: string;
    Platform: string;
    Priority: Integer;
    Source: string;
    Sequence: Integer;
  end;

  TTyKeybindings = array of TTyKeybinding;

  TTyConflict = record
    Chord: string;
    WinnerId: string;
    LoserId: string;
  end;

  TTyConflicts = array of TTyConflict;
  TTyPlaces = array of string;

  TTyKeybindingRegistry = class
  private
    FItems: TTyKeybindings;
    FNext: Integer;
    function InForce(const ABinding: TTyKeybinding): Boolean;
    function IsShadowed(const ABinding: TTyKeybinding): Boolean;
    function PlatformOverlaps(const ARecorded, AQueried: string): Boolean;
    function WhenOverlaps(const ARecorded, AQueried: string): Boolean;
    function WinnerOf(const AFirst, ASecond: TTyKeybinding): Integer;
  public
    constructor Create;
    function RegisterBinding(const ACommandId, AChord, AWhen,
      APlatform: string; APriority: Integer;
      const ASource: string): Integer;
    function TryEffectiveBinding(const ACommandId, APlatform,
      AWhen: string; out ABinding: TTyKeybinding): Boolean;
    function ListConflicts: TTyConflicts;
    function BindingCount: Integer;
    function BindingsOf(const ACommandId: string): TTyKeybindings;
    function ChordOf(const ACommandId: string): string;
    function CommandsFor(const AChord: string;
      const APlaces: array of string): TStringArray;
    procedure Forget(const ACommandId, ASource: string);
  end;

implementation

uses
  tyfpcode.app.keychords;

constructor TTyKeybindingRegistry.Create;
begin
  inherited Create;
  FNext := 0;
end;

function TTyKeybindingRegistry.PlatformOverlaps(const ARecorded,
  AQueried: string): Boolean;
begin
  Result := (ARecorded = '') or (AQueried = '') or (ARecorded = AQueried);
end;

function TTyKeybindingRegistry.WhenOverlaps(const ARecorded,
  AQueried: string): Boolean;
begin
  Result := (ARecorded = '') or (AQueried = '') or (ARecorded = AQueried);
end;

function TTyKeybindingRegistry.WinnerOf(const AFirst,
  ASecond: TTyKeybinding): Integer;
begin
  if AFirst.Priority <> ASecond.Priority then
  begin
    if AFirst.Priority > ASecond.Priority then
      Exit(0);
    Exit(1);
  end;
  if AFirst.Sequence <= ASecond.Sequence then
    Exit(0);
  Result := 1;
end;

function TTyKeybindingRegistry.RegisterBinding(const ACommandId, AChord,
  AWhen, APlatform: string; APriority: Integer;
  const ASource: string): Integer;
var
  Current: TTyKeybinding;
begin
  Inc(FNext);
  Current.CommandId := ACommandId;
  Current.Chord := NormalChord(AChord);
  Current.WhenClause := AWhen;
  Current.Platform := APlatform;
  Current.Priority := APriority;
  Current.Source := ASource;
  Current.Sequence := FNext;
  SetLength(FItems, Length(FItems) + 1);
  FItems[High(FItems)] := Current;
  Result := Current.Sequence;
end;

function TTyKeybindingRegistry.TryEffectiveBinding(const ACommandId,
  APlatform, AWhen: string; out ABinding: TTyKeybinding): Boolean;
var
  Best: Integer;
  I: Integer;
begin
  Best := -1;
  for I := 0 to High(FItems) do
  begin
    if (FItems[I].CommandId <> ACommandId) or not InForce(FItems[I]) or
      (FItems[I].Chord = '') then
      Continue;
    if PlatformOverlaps(FItems[I].Platform, APlatform) = False then
      Continue;
    if WhenOverlaps(FItems[I].WhenClause, AWhen) = False then
      Continue;
    if Best < 0 then
      Best := I
    else if WinnerOf(FItems[I], FItems[Best]) = 0 then
      Best := I;
  end;
  Result := Best >= 0;
  if Result then
    ABinding := FItems[Best]
  else
    ABinding := Default(TTyKeybinding);
end;

function TTyKeybindingRegistry.ListConflicts: TTyConflicts;
var
  Current: TTyConflict;
  I: Integer;
  J: Integer;
  Winner: Integer;
begin
  Result := nil;
  for I := 0 to High(FItems) do
    for J := I + 1 to High(FItems) do
    begin
      if (FItems[I].Chord = '') or not InForce(FItems[I]) or
        not InForce(FItems[J]) then
        Continue;
      if FItems[I].CommandId = FItems[J].CommandId then
        Continue;
      if FItems[I].Chord <> FItems[J].Chord then
        Continue;
      if PlatformOverlaps(FItems[I].Platform, FItems[J].Platform) = False then
        Continue;
      if WhenOverlaps(FItems[I].WhenClause, FItems[J].WhenClause) = False then
        Continue;
      Winner := WinnerOf(FItems[I], FItems[J]);
      Current.Chord := FItems[I].Chord;
      if Winner = 0 then
      begin
        Current.WinnerId := FItems[I].CommandId;
        Current.LoserId := FItems[J].CommandId;
      end
      else
      begin
        Current.WinnerId := FItems[J].CommandId;
        Current.LoserId := FItems[I].CommandId;
      end;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Current;
    end;
end;

function TTyKeybindingRegistry.BindingCount: Integer;
begin
  Result := Length(FItems);
end;

function TTyKeybindingRegistry.InForce(
  const ABinding: TTyKeybinding): Boolean;
var
  Other: TTyKeybinding;
begin
  for Other in FItems do
    if (Other.CommandId = ABinding.CommandId) and
      (Other.Priority > ABinding.Priority) and
      PlatformOverlaps(Other.Platform, ABinding.Platform) then
      Exit(False);
  Result := True;
end;

function TTyKeybindingRegistry.BindingsOf(
  const ACommandId: string): TTyKeybindings;
var
  Binding: TTyKeybinding;
begin
  Result := nil;
  for Binding in FItems do
    if (Binding.CommandId = ACommandId) and (Binding.Chord <> '') and
      InForce(Binding) then
      Result := Concat(Result, [Binding]);
end;

function TTyKeybindingRegistry.IsShadowed(
  const ABinding: TTyKeybinding): Boolean;
var
  Other: TTyKeybinding;
begin
  for Other in FItems do
    if (Other.Chord = ABinding.Chord) and
      (Other.CommandId <> ABinding.CommandId) and
      (Other.Priority > ABinding.Priority) and InForce(Other) and
      PlatformOverlaps(Other.Platform, ABinding.Platform) and
      ((Other.WhenClause = '') or
      (Other.WhenClause = ABinding.WhenClause)) then
      Exit(True);
  Result := False;
end;

function TTyKeybindingRegistry.ChordOf(const ACommandId: string): string;
var
  Binding: TTyKeybinding;
begin
  for Binding in BindingsOf(ACommandId) do
    if not IsShadowed(Binding) then
      Exit(Binding.Chord);
  Result := '';
end;

function TTyKeybindingRegistry.CommandsFor(const AChord: string;
  const APlaces: array of string): TStringArray;
var
  Binding: TTyKeybinding;
  Found: TTyKeybindings;
  Index, Place: Integer;
  Wanted: string;

  function Holds(const AWhen: string): Boolean;
  var
    Name: string;
  begin
    for Name in APlaces do
      if Name = AWhen then
        Exit(True);
    Result := AWhen = '';
  end;

  function ComesFirst(const AFirst, ASecond: TTyKeybinding): Boolean;
  begin
    if AFirst.Priority <> ASecond.Priority then
      Exit(AFirst.Priority > ASecond.Priority);
    if (AFirst.WhenClause = '') <> (ASecond.WhenClause = '') then
      Exit(AFirst.WhenClause <> '');
    Result := AFirst.Sequence < ASecond.Sequence;
  end;

begin
  Result := nil;
  Found := nil;
  Wanted := NormalChord(AChord);
  if Wanted = '' then
    Exit;
  for Binding in FItems do
    if (Binding.Chord = Wanted) and Holds(Binding.WhenClause) and
      InForce(Binding) then
    begin
      Place := Length(Found);
      while (Place > 0) and ComesFirst(Binding, Found[Place - 1]) do
        Dec(Place);
      SetLength(Found, Length(Found) + 1);
      for Index := High(Found) downto Place + 1 do
        Found[Index] := Found[Index - 1];
      Found[Place] := Binding;
    end;
  SetLength(Result, Length(Found));
  for Index := 0 to High(Found) do
    Result[Index] := Found[Index].CommandId;
end;

procedure TTyKeybindingRegistry.Forget(const ACommandId, ASource: string);
var
  Index, Kept: Integer;
begin
  Kept := 0;
  for Index := 0 to High(FItems) do
    if (FItems[Index].CommandId <> ACommandId) or
      (FItems[Index].Source <> ASource) then
    begin
      FItems[Kept] := FItems[Index];
      Inc(Kept);
    end;
  SetLength(FItems, Kept);
end;

end.
