unit tyfpcode.debug.typedtext;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

function TypedText(const ATyped: string): string;

implementation

const
  LastCharacter = $10FFFF;

function CharacterText(ANumber: Integer): string;
var
  High_, Low_: Integer;
  Wide: UnicodeString;
begin
  if ANumber < $10000 then
    Wide := WideChar(ANumber)
  else
  begin
    High_ := $D800 + (ANumber - $10000) div $400;
    Low_ := $DC00 + (ANumber - $10000) mod $400;
    Wide := WideChar(High_);
    Wide := Wide + WideChar(Low_);
  end;
  Result := UTF8Encode(Wide);
end;

function TypedText(const ATyped: string): string;
var
  At, Number, Start: Integer;
  HasQuotes: Boolean;
  Text, Typed: string;
begin
  Result := ATyped;
  Typed := Trim(ATyped);
  Text := '';
  HasQuotes := False;
  At := 1;
  while At <= Length(Typed) do
    case Typed[At] of
      '''':
        begin
          HasQuotes := True;
          Inc(At);
          repeat
            if At > Length(Typed) then
              Exit;
            if Typed[At] = '''' then
            begin
              Inc(At);
              if (At > Length(Typed)) or (Typed[At] <> '''') then
                Break;
            end;
            Text := Text + Typed[At];
            Inc(At);
          until False;
        end;
      '#':
        begin
          Start := At + 1;
          At := Start;
          if (At <= Length(Typed)) and (Typed[At] = '$') then
          begin
            Inc(At);
            while (At <= Length(Typed)) and
              (Typed[At] in ['0'..'9', 'A'..'F', 'a'..'f']) do
              Inc(At);
          end
          else
            while (At <= Length(Typed)) and (Typed[At] in ['0'..'9']) do
              Inc(At);
          if not TryStrToInt(Copy(Typed, Start, At - Start), Number) or
            (Number < 0) or (Number > LastCharacter) then
            Exit;
          Text := Text + CharacterText(Number);
        end;
    else
      Exit;
    end;
  if HasQuotes then
    Result := Text;
end;

end.
