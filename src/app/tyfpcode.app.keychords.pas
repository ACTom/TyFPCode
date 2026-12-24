unit tyfpcode.app.keychords;

{$mode objfpc}{$H+}

interface

uses
  Classes;

function TryParseChord(const AText: string; out AKey: Word;
  out AShift: TShiftState): Boolean;
function ChordText(AKey: Word; AShift: TShiftState): string;
function NormalChord(const AText: string): string;
function IsCommandChord(const AText: string): Boolean;

implementation

uses
  SysUtils;

type
  TTyKeyName = record
    Name: string;
    Key: Word;
  end;

const
  FirstFunctionKey = $70;
  LastFunctionKey = 24;
  ModifierNames: array[0..3] of string = ('Ctrl', 'Shift', 'Alt', 'Meta');
  Modifiers: array[0..3] of TShiftStateEnum = (ssCtrl, ssShift, ssAlt,
    ssMeta);
  KeyNames: array[0..40] of TTyKeyName = (
    (Name: 'Backspace'; Key: $08), (Name: 'Tab'; Key: $09),
    (Name: 'Enter'; Key: $0D), (Name: 'Esc'; Key: $1B),
    (Name: 'Space'; Key: $20), (Name: 'PageUp'; Key: $21),
    (Name: 'PageDown'; Key: $22), (Name: 'End'; Key: $23),
    (Name: 'Home'; Key: $24), (Name: 'Left'; Key: $25),
    (Name: 'Up'; Key: $26), (Name: 'Right'; Key: $27),
    (Name: 'Down'; Key: $28), (Name: 'Insert'; Key: $2D),
    (Name: 'Delete'; Key: $2E), (Name: 'Num0'; Key: $60),
    (Name: 'Num1'; Key: $61), (Name: 'Num2'; Key: $62),
    (Name: 'Num3'; Key: $63), (Name: 'Num4'; Key: $64),
    (Name: 'Num5'; Key: $65), (Name: 'Num6'; Key: $66),
    (Name: 'Num7'; Key: $67), (Name: 'Num8'; Key: $68),
    (Name: 'Num9'; Key: $69), (Name: ';'; Key: $BA), (Name: '='; Key: $BB),
    (Name: ','; Key: $BC), (Name: '-'; Key: $BD), (Name: '.'; Key: $BE),
    (Name: '/'; Key: $BF), (Name: '`'; Key: $C0), (Name: '['; Key: $DB),
    (Name: '\'; Key: $DC), (Name: ']'; Key: $DD), (Name: ''''; Key: $DE),
    (Name: 'Pause'; Key: $13), (Name: 'NumPlus'; Key: $6B),
    (Name: 'NumMinus'; Key: $6D), (Name: 'NumTimes'; Key: $6A),
    (Name: 'NumDivide'; Key: $6F));

function KeyOf(const AName: string): Word;
var
  Entry: TTyKeyName;
  Number: Integer;
begin
  Result := 0;
  if AName = '' then
    Exit;
  if (Length(AName) = 1) and (UpCase(AName[1]) in ['A'..'Z', '0'..'9']) then
    Exit(Ord(UpCase(AName[1])));
  if (UpCase(AName[1]) = 'F') and
    TryStrToInt(Copy(AName, 2, Length(AName)), Number) and
    (Number in [1..LastFunctionKey]) then
    Exit(FirstFunctionKey + Number - 1);
  for Entry in KeyNames do
    if SameText(Entry.Name, AName) then
      Exit(Entry.Key);
end;

function NameOf(AKey: Word): string;
var
  Entry: TTyKeyName;
begin
  if AKey in [Ord('A')..Ord('Z'), Ord('0')..Ord('9')] then
    Exit(Chr(AKey));
  if (AKey >= FirstFunctionKey) and
    (AKey < FirstFunctionKey + LastFunctionKey) then
    Exit('F' + IntToStr(AKey - FirstFunctionKey + 1));
  for Entry in KeyNames do
    if Entry.Key = AKey then
      Exit(Entry.Name);
  Result := '';
end;

function TryParseChord(const AText: string; out AKey: Word;
  out AShift: TShiftState): Boolean;
var
  Index: Integer;
  Rest: string;
  Took: Boolean;
begin
  AKey := 0;
  AShift := [];
  Rest := Trim(AText);
  repeat
    Took := False;
    for Index := 0 to High(ModifierNames) do
      if SameText(Copy(Rest, 1, Length(ModifierNames[Index]) + 1),
        ModifierNames[Index] + '+') then
      begin
        Include(AShift, Modifiers[Index]);
        Delete(Rest, 1, Length(ModifierNames[Index]) + 1);
        Took := True;
      end;
  until not Took;
  AKey := KeyOf(Rest);
  Result := AKey <> 0;
  if not Result then
    AShift := [];
end;

function ChordText(AKey: Word; AShift: TShiftState): string;
var
  Index: Integer;
  Name: string;
begin
  Result := '';
  Name := NameOf(AKey);
  if Name = '' then
    Exit;
  for Index := 0 to High(ModifierNames) do
    if Modifiers[Index] in AShift then
      Result := Result + ModifierNames[Index] + '+';
  Result := Result + Name;
end;

function NormalChord(const AText: string): string;
var
  Key: Word;
  Shift: TShiftState;
begin
  if TryParseChord(AText, Key, Shift) then
    Result := ChordText(Key, Shift)
  else
    Result := '';
end;

function IsCommandChord(const AText: string): Boolean;
var
  Key: Word;
  Shift: TShiftState;
begin
  Result := TryParseChord(AText, Key, Shift) and
    ((Shift * [ssCtrl, ssAlt, ssMeta] <> []) or ((Key >= FirstFunctionKey)
    and (Key < FirstFunctionKey + LastFunctionKey)));
end;

end.
