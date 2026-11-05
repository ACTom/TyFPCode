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

  TTyKeybindingRegistry = class
  private
    FItems: TTyKeybindings;
    FNext: Integer;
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
  end;

implementation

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
  Current.Chord := AChord;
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
    if FItems[I].CommandId <> ACommandId then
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

end.
