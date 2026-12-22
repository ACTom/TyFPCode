unit tyfpcode.core.paths;

{$mode objfpc}{$H+}

interface

function ExpandedPath(const APath: string): string;
function SameExpandedPath(const ALeft, ARight: string): Boolean;

implementation

uses
  SysUtils;

const
  {$IFDEF WINDOWS}
  FileNameCaseInsensitive = True;
  {$ELSE}
  FileNameCaseInsensitive = False;
  {$ENDIF}

function IsExpanded(const APath: string): Boolean;
var
  Index, First: Integer;
begin
  Result := False;
  {$IFDEF WINDOWS}
  if (Length(APath) < 3) or not (APath[1] in ['A'..'Z']) or
    (APath[2] <> DriveSeparator) or (APath[3] <> PathDelim) then
    Exit;
  First := 3;
  {$ELSE}
  if (APath = '') or (APath[1] <> PathDelim) then
    Exit;
  First := 1;
  {$ENDIF}
  for Index := First to Length(APath) do
  begin
    if (APath[Index] <> PathDelim) and
      (APath[Index] in AllowDirectorySeparators) then
      Exit;
    if (APath[Index] = PathDelim) and (Index < Length(APath)) and
      ((APath[Index + 1] = '.') or
      (APath[Index + 1] in AllowDirectorySeparators)) then
      Exit;
  end;
  Result := True;
end;

function ExpandedPath(const APath: string): string;
begin
  if IsExpanded(APath) then
    Result := APath
  else
    Result := ExpandFileName(APath);
end;

function SameExpandedPath(const ALeft, ARight: string): Boolean;
var
  Left, Right: Integer;
begin
  if ALeft = ARight then
    Exit(True);
  Left := Length(ALeft);
  Right := Length(ARight);
  while (Left > 0) and (Right > 0) do
  begin
    if (ALeft[Left] > #127) or (ARight[Right] > #127) then
      Exit(SameFileName(ALeft, ARight));
    if (ALeft[Left] <> ARight[Right]) and
      (not FileNameCaseInsensitive or
      (UpCase(ALeft[Left]) <> UpCase(ARight[Right]))) then
      Exit(False);
    Dec(Left);
    Dec(Right);
  end;
  Result := Left = Right;
end;

end.
