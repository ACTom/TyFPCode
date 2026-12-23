unit tyfpcode.worker.columns;

{$mode objfpc}{$H+}

interface

uses
  CodeCache;

function CharacterColumn(ACode: TCodeBuffer; ALine,
  AByteColumn: Integer): Integer;
function ByteColumn(ACode: TCodeBuffer; ALine,
  ACharacterColumn: Integer): Integer;

implementation

uses
  SysUtils;

function IsPlain(const AText: string): Boolean;
var
  Sign: Char;
begin
  for Sign in AText do
    if Ord(Sign) > 127 then
      Exit(False);
  Result := True;
end;

function CharacterColumn(ACode: TCodeBuffer; ALine,
  AByteColumn: Integer): Integer;
var
  Before: string;
begin
  Result := AByteColumn;
  if (ACode = nil) or (ALine < 1) or (AByteColumn < 2) or
    (ALine > ACode.LineCount) then
    Exit;
  Before := Copy(ACode.GetLine(ALine - 1, False), 1, AByteColumn - 1);
  if not IsPlain(Before) then
    Result := AByteColumn - Length(Before) + Length(UTF8Decode(Before));
end;

function ByteColumn(ACode: TCodeBuffer; ALine,
  ACharacterColumn: Integer): Integer;
var
  Before: UnicodeString;
  Line: string;
begin
  Result := ACharacterColumn;
  if (ACode = nil) or (ALine < 1) or (ACharacterColumn < 2) or
    (ALine > ACode.LineCount) then
    Exit;
  Line := ACode.GetLine(ALine - 1, False);
  if IsPlain(Line) then
    Exit;
  Before := Copy(UTF8Decode(Line), 1, ACharacterColumn - 1);
  Result := ACharacterColumn - Length(Before) + Length(UTF8Encode(Before));
end;

end.
