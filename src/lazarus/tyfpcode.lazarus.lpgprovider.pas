unit tyfpcode.lazarus.lpgprovider;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.projectgroup;

type
  TTyLpgProvider = class
  public
    class function TryOpen(const APath: string; out AGroup: TTyProjectGroup;
      out AErrorReason: string): Boolean; static;
  end;

implementation

uses
  laz2_DOM, tyfpcode.lazarus.lpifile;

const
  TargetName = 'Target';

function ChildElement(AParent: TDOMNode; const AName: string): TDOMElement;
var
  Node: TDOMNode;
begin
  Result := nil;
  if not Assigned(AParent) then
    Exit;
  Node := AParent.FirstChild;
  while Assigned(Node) do
  begin
    if (Node.NodeType = ELEMENT_NODE) and (Node.NodeName = AName) then
      Exit(TDOMElement(Node));
    Node := Node.NextSibling;
  end;
end;

function AttributeText(AElement: TDOMElement; const AName: string): string;
begin
  Result := '';
  if Assigned(AElement) then
    Result := AElement.GetAttribute(AName);
end;

function ResolvedAgainst(const ARoot, ADeclared: string): string;
begin
  if ExtractFileDrive(SetDirSeparators(ADeclared)) <> '' then
    Exit(ExpandFileName(SetDirSeparators(ADeclared)));
  Result := ExpandFileName(IncludeTrailingPathDelimiter(ARoot) +
    SetDirSeparators(ADeclared));
end;

function IsTargetName(const AName: string): Boolean;
var
  Number: Integer;
begin
  Result := (AName = TargetName) or ((Pos(TargetName, AName) = 1) and
    TryStrToInt(Copy(AName, Length(TargetName) + 1, MaxInt), Number));
end;

procedure GroupTargets(AGroup: TTyProjectGroup; ATargets: TDOMElement);
var
  Declared: string;
  ModeElement: TDOMNode;
  ModeNode: TDOMNode;
  Modes: array of string;
  Resolved: string;
  TargetElement: TDOMNode;
begin
  Modes := nil;
  if not Assigned(ATargets) then
    Exit;
  TargetElement := ATargets.FirstChild;
  while Assigned(TargetElement) do
  begin
    if (TargetElement.NodeType = ELEMENT_NODE) and
      IsTargetName(TargetElement.NodeName) then
    begin
      Declared := AttributeText(TDOMElement(TargetElement), 'FileName');
      if Declared <> '' then
      begin
        SetLength(Modes, 0);
        ModeElement := ChildElement(TargetElement, 'BuildModes');
        if Assigned(ModeElement) then
        begin
          ModeNode := ModeElement.FirstChild;
          while Assigned(ModeNode) do
          begin
            if (ModeNode.NodeType = ELEMENT_NODE) and
              (ModeNode.NodeName = 'Mode') then
            begin
              SetLength(Modes, Length(Modes) + 1);
              Modes[High(Modes)] :=
                AttributeText(TDOMElement(ModeNode), 'Name');
            end;
            ModeNode := ModeNode.NextSibling;
          end;
        end;
        Resolved := ResolvedAgainst(AGroup.Root, Declared);
        AGroup.AddTarget(Resolved, FileExists(Resolved), Modes);
      end;
    end;
    TargetElement := TargetElement.NextSibling;
  end;
end;

class function TTyLpgProvider.TryOpen(const APath: string;
  out AGroup: TTyProjectGroup; out AErrorReason: string): Boolean;
var
  GroupElement: TDOMElement;
  LpgFile: TTyLpiFile;
  Root: string;
begin
  AGroup := nil;
  AErrorReason := '';
  Result := False;
  LpgFile := TTyLpiFile.Create;
  try
    if not LpgFile.LoadFromFile(APath) then
    begin
      AErrorReason := LpgFile.ErrorReason;
      Exit(False);
    end;
    GroupElement := ChildElement(
      ChildElement(LpgFile.Document.DocumentElement, 'ProjectGroup'),
      'Targets');
    if not Assigned(ChildElement(LpgFile.Document.DocumentElement,
      'ProjectGroup')) then
    begin
      AErrorReason := 'The project group has no ProjectGroup element: ' +
        LpgFile.Path;
      Exit(False);
    end;
    Root := ExcludeTrailingPathDelimiter(ExtractFilePath(LpgFile.Path));
    AGroup := TTyProjectGroup.Create(LpgFile.Path, Root,
      LpgFile.OriginalBytes);
    GroupTargets(AGroup, GroupElement);
  finally
    LpgFile.Free;
  end;
  Result := True;
end;

end.
