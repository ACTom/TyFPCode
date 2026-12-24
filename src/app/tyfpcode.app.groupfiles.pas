unit tyfpcode.app.groupfiles;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.app.projectunits, tyfpcode.lazarus.lpgtext;

type
  TTyGroupFiles = class
  private
    FTexts: ITyProjectTexts;
    function Open(const AGroup: string; out AFile: TTyLpgText;
      out AReason: string): Boolean;
    function Save(const AGroup: string; AFile: TTyLpgText;
      out AReason: string): Boolean;
  public
    constructor Create(const ATexts: ITyProjectTexts);
    function Make(const APath: string; out AReason: string): Boolean;
    function Add(const AGroup, APath: string; const AModes: TStringArray;
      out AReason: string): Boolean;
    function Remove(const AGroup, APath: string;
      out AReason: string): Boolean;
    function Move(const AGroup, APath: string; AUp: Boolean;
      out AReason: string): Boolean;
  end;

function IsGroupMember(const APath: string): Boolean;

resourcestring
  GroupNotRead = 'The project group %s cannot be read.';
  GroupIsNone = '%s is not a project group.';
  GroupDoesNotList = 'The project group does not list %s.';
  GroupTakesProjects = 'A project group takes projects (.lpi) and packages ' +
    '(.lpk), not %s.';

implementation

function IsGroupMember(const APath: string): Boolean;
begin
  Result := SameText(ExtractFileExt(APath), '.lpi') or
    SameText(ExtractFileExt(APath), '.lpk');
end;

function DeclaredIn(const AGroup, APath: string): string;
begin
  Result := APath;
  if SameText(ExtractFileDrive(AGroup), ExtractFileDrive(APath)) then
    Result := ExtractRelativePath(ExtractFilePath(AGroup), APath);
end;

constructor TTyGroupFiles.Create(const ATexts: ITyProjectTexts);
begin
  inherited Create;
  FTexts := ATexts;
end;

function TTyGroupFiles.Open(const AGroup: string; out AFile: TTyLpgText;
  out AReason: string): Boolean;
var
  Text: string;
begin
  AReason := '';
  AFile := nil;
  Result := FTexts.Read(AGroup, Text);
  if not Result then
  begin
    AReason := Format(GroupNotRead, [AGroup]);
    Exit;
  end;
  AFile := TTyLpgText.Create(Text);
  Result := AFile.IsGroup;
  if Result then
    Exit;
  FreeAndNil(AFile);
  AReason := Format(GroupIsNone, [AGroup]);
end;

function TTyGroupFiles.Save(const AGroup: string; AFile: TTyLpgText;
  out AReason: string): Boolean;
begin
  Result := FTexts.Write(AGroup, AFile.Text, AReason);
end;

function TTyGroupFiles.Make(const APath: string;
  out AReason: string): Boolean;
var
  Stream: TFileStream;
begin
  AReason := '';
  Result := False;
  try
    Stream := TFileStream.Create(APath, fmCreate);
    try
      Stream.WriteBuffer(NewLpgText[1], Length(NewLpgText));
    finally
      Stream.Free;
    end;
    Result := True;
  except
    on E: Exception do
      AReason := E.Message;
  end;
end;

function TTyGroupFiles.Add(const AGroup, APath: string;
  const AModes: TStringArray; out AReason: string): Boolean;
var
  Group: TTyLpgText;
begin
  if not IsGroupMember(APath) then
  begin
    AReason := Format(GroupTakesProjects, [ExtractFileName(APath)]);
    Exit(False);
  end;
  Result := Open(AGroup, Group, AReason);
  if not Result then
    Exit;
  try
    Result := Group.Add(DeclaredIn(AGroup, APath), AModes) and
      Save(AGroup, Group, AReason);
  finally
    Group.Free;
  end;
end;

function TTyGroupFiles.Remove(const AGroup, APath: string;
  out AReason: string): Boolean;
var
  Group: TTyLpgText;
begin
  Result := Open(AGroup, Group, AReason);
  if not Result then
    Exit;
  try
    Result := Group.Remove(DeclaredIn(AGroup, APath)) or
      Group.Remove(APath);
    if Result then
      Result := Save(AGroup, Group, AReason)
    else
      AReason := Format(GroupDoesNotList, [APath]);
  finally
    Group.Free;
  end;
end;

function TTyGroupFiles.Move(const AGroup, APath: string; AUp: Boolean;
  out AReason: string): Boolean;
var
  Group: TTyLpgText;
begin
  Result := Open(AGroup, Group, AReason);
  if not Result then
    Exit;
  try
    Result := (Group.Move(DeclaredIn(AGroup, APath), AUp) or
      Group.Move(APath, AUp)) and Save(AGroup, Group, AReason);
  finally
    Group.Free;
  end;
end;

end.
