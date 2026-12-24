unit tyfpcode.core.filemasks;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TTyFileMasks = class
  private
    FLeaves: array of string;
    FTakes: array of string;
    function Fits(const AMask, APath: string): Boolean;
  public
    constructor Create(const AText: string);
    function Matches(const APath: string): Boolean;
  end;

function MatchesMask(const AName, AMask: string): Boolean;

implementation

function MatchesMask(const AName, AMask: string): Boolean;
var
  InMask, InName, StarMask, StarName: Integer;
begin
  InMask := 1;
  InName := 1;
  StarMask := 0;
  StarName := 0;
  while InName <= Length(AName) do
    if (InMask <= Length(AMask)) and (AMask[InMask] = '*') then
    begin
      StarMask := InMask;
      StarName := InName;
      Inc(InMask);
    end
    else if (InMask <= Length(AMask)) and ((AMask[InMask] = '?') or
      (AMask[InMask] = AName[InName])) then
    begin
      Inc(InMask);
      Inc(InName);
    end
    else if StarMask > 0 then
    begin
      Inc(StarName);
      InName := StarName;
      InMask := StarMask + 1;
    end
    else
      Exit(False);
  while (InMask <= Length(AMask)) and (AMask[InMask] = '*') do
    Inc(InMask);
  Result := InMask > Length(AMask);
end;

constructor TTyFileMasks.Create(const AText: string);
var
  Part: string;
begin
  inherited Create;
  for Part in AText.Split([';', ',']) do
    if Trim(Part) = '' then
      Continue
    else if (Trim(Part)[1] = '-') and (Length(Trim(Part)) > 1) then
      Insert(LowerCase(Trim(Copy(Trim(Part), 2, MaxInt))), FLeaves,
        Length(FLeaves))
    else
      Insert(LowerCase(Trim(Part)), FTakes, Length(FTakes));
end;

function TTyFileMasks.Fits(const AMask, APath: string): Boolean;
var
  Path: string;
begin
  Path := LowerCase(StringReplace(APath, '\', '/', [rfReplaceAll]));
  if Pos('/', AMask) + Pos('\', AMask) > 0 then
    Result := MatchesMask(Path, '*' + StringReplace(AMask, '\', '/',
      [rfReplaceAll]))
  else if (Pos('*', AMask) = 0) and (Pos('?', AMask) = 0) and
    (AMask[1] = '.') then
    Result := MatchesMask(Path, '*' + AMask)
  else
    Result := MatchesMask(Copy(Path, LastDelimiter('/', Path) + 1, MaxInt),
      AMask);
end;

function TTyFileMasks.Matches(const APath: string): Boolean;
var
  Mask: string;
begin
  for Mask in FLeaves do
    if Fits(Mask, APath) then
      Exit(False);
  Result := Length(FTakes) = 0;
  for Mask in FTakes do
    if Fits(Mask, APath) then
      Exit(True);
end;

end.
