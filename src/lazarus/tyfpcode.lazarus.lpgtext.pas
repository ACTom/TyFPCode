unit tyfpcode.lazarus.lpgtext;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, tyfpcode.lazarus.lpitext;

type
  TTyLpgText = class
  private
    FFile: TTyLpiText;
    function Delimiter: Char;
    function GetProblem: string;
    function GetText: string;
    function NumberOf(const AFile: string): Integer;
  public
    constructor Create(const AText: string);
    destructor Destroy; override;
    function IsGroup: Boolean;
    function Targets: TStringArray;
    function Add(const AFile: string; const AModes: TStringArray): Boolean;
    function Remove(const AFile: string): Boolean;
    function Move(const AFile: string; AUp: Boolean): Boolean;
    property Problem: string read GetProblem;
    property Text: string read GetText;
  end;

const
  NewLpgText =
    '<?xml version="1.0" encoding="UTF-8"?>'#10 +
    '<CONFIG>'#10 +
    '  <ProjectGroup FileVersion="2"/>'#10 +
    '</CONFIG>'#10;

implementation

const
  GroupPart = 'ProjectGroup';
  TargetsList = GroupPart + '/Targets';
  TargetName = 'Target';
  FirstTarget = 0;

function TargetPath(ANumber: Integer): string;
begin
  Result := Format('%s/#%d', [TargetsList, ANumber]);
end;

function Plain(const AFile: string): string;
begin
  Result := StringReplace(AFile, '\', '/', [rfReplaceAll]);
end;

constructor TTyLpgText.Create(const AText: string);
begin
  inherited Create;
  FFile := TTyLpiText.Create(AText);
end;

destructor TTyLpgText.Destroy;
begin
  FFile.Free;
  inherited Destroy;
end;

function TTyLpgText.GetProblem: string;
begin
  Result := FFile.Problem;
end;

function TTyLpgText.GetText: string;
begin
  Result := FFile.Text;
end;

function TTyLpgText.IsGroup: Boolean;
begin
  Result := FFile.HasAt(GroupPart);
end;

function TTyLpgText.Targets: TStringArray;
var
  Index: Integer;
begin
  Result := nil;
  SetLength(Result, FFile.CountAt(TargetsList, TargetName));
  for Index := 0 to High(Result) do
    Result[Index] := FFile.ValueAt(TargetPath(Index + 1) + '/FileName');
end;

function TTyLpgText.NumberOf(const AFile: string): Integer;
var
  Known: TStringArray;
begin
  Known := Targets;
  for Result := 1 to Length(Known) do
    if SameText(Plain(Known[Result - 1]), Plain(AFile)) then
      Exit;
  Result := 0;
end;

function TTyLpgText.Delimiter: Char;
var
  Known: string;
begin
  for Known in Targets do
    if Pos('\', Known) > 0 then
      Exit('\');
  Result := '/';
end;

function TTyLpgText.Add(const AFile: string;
  const AModes: TStringArray): Boolean;
var
  Index: Integer;
  Lines: TStringArray;
  Written: string;
begin
  Result := IsGroup;
  if not Result or (NumberOf(AFile) > 0) then
    Exit;
  Written := StringReplace(Plain(AFile), '/', Delimiter, [rfReplaceAll]);
  Lines := nil;
  if (Length(AModes) > 0) and not FFile.KeepsCounts then
    Lines := ['<BuildModes>', '</BuildModes>'];
  FFile.AppendAt(TargetsList, TargetName, FirstTarget, Lines);
  FFile.SetValueAt(TargetPath(Length(Targets)) + '/FileName', Written);
  if Lines = nil then
    Exit;
  for Index := 0 to High(AModes) do
  begin
    FFile.AppendAt(TargetPath(Length(Targets)) + '/BuildModes', 'Mode', 1,
      []);
    FFile.SetValueAt(Format('%s/BuildModes/#%d/Name',
      [TargetPath(Length(Targets)), Index + 1]), AModes[Index]);
  end;
end;

function TTyLpgText.Remove(const AFile: string): Boolean;
var
  Number: Integer;
begin
  Number := NumberOf(AFile);
  Result := Number > 0;
  if Result then
    FFile.DropAt(TargetsList, TargetName, FirstTarget, Number);
end;

function TTyLpgText.Move(const AFile: string; AUp: Boolean): Boolean;
var
  Number: Integer;
begin
  Number := NumberOf(AFile);
  Result := (Number > 0) and ((AUp and (Number > 1)) or
    (not AUp and (Number < Length(Targets))));
  if Result then
    FFile.SwapAt(TargetsList, Number - Ord(AUp));
end;

end.
