unit tyfpcode.lazarus.lpiprovider;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.project;

type
  TTyLpiProvider = class
  public
    class function TryOpen(const APath: string; out AProject: TTyProject;
      out AErrorReason: string): Boolean; static;
  end;

implementation

uses
  laz2_DOM, tyfpcode.lazarus.lpifile;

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

function ChildValue(AParent: TDOMNode; const AChildName: string): string;
begin
  Result := AttributeText(ChildElement(AParent, AChildName), 'Value');
end;

function DeclaredCount(AElement: TDOMElement): Integer;
begin
  Result := StrToIntDef(AttributeText(AElement, 'Count'), 0);
end;

function ResolvedAgainst(const ARoot, ADeclared: string): string;
begin
  Result := ExpandFileName(IncludeTrailingPathDelimiter(ARoot) +
    SetDirSeparators(ADeclared));
end;

function TargetPath(AParent: TDOMNode; const ARoot: string): string;
var
  Declared: string;
begin
  Result := '';
  Declared := ChildValue(ChildElement(AParent, 'Target'), 'Filename');
  if Declared = '' then
    Exit;
  Result := ResolvedAgainst(ARoot, Declared);
end;

procedure ProjectUnits(AProject: TTyProject; AProjectOptions: TDOMElement);
var
  Container: TDOMElement;
  Declared: string;
  Index: Integer;
  Resolved: string;
  UnitElement: TDOMElement;
begin
  Container := ChildElement(AProjectOptions, 'Units');
  for Index := 0 to DeclaredCount(Container) - 1 do
  begin
    UnitElement := ChildElement(Container, 'Unit' + IntToStr(Index));
    if not Assigned(UnitElement) then
      Continue;
    Declared := ChildValue(UnitElement, 'Filename');
    if Declared = '' then
      Continue;
    Resolved := ResolvedAgainst(AProject.Root, Declared);
    AProject.AddUnit(Resolved, ChildValue(UnitElement, 'UnitName'),
      FileExists(Resolved));
  end;
end;

procedure ProjectBuildModes(AProject: TTyProject;
  AProjectOptions: TDOMElement);
var
  Container: TDOMElement;
  Index: Integer;
  ModeElement: TDOMElement;
begin
  Container := ChildElement(AProjectOptions, 'BuildModes');
  for Index := 1 to DeclaredCount(Container) do
  begin
    ModeElement := ChildElement(Container, 'Item' + IntToStr(Index));
    if not Assigned(ModeElement) then
      Continue;
    AProject.AddBuildMode(AttributeText(ModeElement, 'Name'),
      AttributeText(ModeElement, 'Default') = 'True',
      TargetPath(ChildElement(ModeElement, 'CompilerOptions'),
        AProject.Root));
  end;
end;

procedure ProjectPackages(AProject: TTyProject; AProjectOptions: TDOMElement);
var
  Container: TDOMElement;
  Index: Integer;
  ItemElement: TDOMElement;
  PackageName: string;
begin
  Container := ChildElement(AProjectOptions, 'RequiredPackages');
  for Index := 1 to DeclaredCount(Container) do
  begin
    ItemElement := ChildElement(Container, 'Item' + IntToStr(Index));
    PackageName := ChildValue(ItemElement, 'PackageName');
    if PackageName <> '' then
      AProject.AddPackage(PackageName);
  end;
end;

procedure ProjectSearchPaths(AProject: TTyProject;
  ACompilerOptions: TDOMElement);
var
  Container: TDOMElement;

  procedure AddEach(const ADeclared: string; AAsInclude: Boolean);
  var
    Piece, Rest: string;
    Cut: Integer;
  begin
    Rest := ADeclared;
    while Rest <> '' do
    begin
      Cut := Pos(';', Rest);
      if Cut = 0 then
      begin
        Piece := Rest;
        Rest := '';
      end
      else
      begin
        Piece := Copy(Rest, 1, Cut - 1);
        Delete(Rest, 1, Cut);
      end;
      Piece := Trim(Piece);
      if Piece = '' then
        Continue;
      if AAsInclude then
        AProject.AddIncludePath(ResolvedAgainst(AProject.Root, Piece))
      else
        AProject.AddUnitPath(ResolvedAgainst(AProject.Root, Piece));
    end;
  end;

begin
  Container := ChildElement(ACompilerOptions, 'SearchPaths');
  if not Assigned(Container) then
    Exit;
  AddEach(ChildValue(Container, 'IncludeFiles'), True);
  AddEach(ChildValue(Container, 'OtherUnitFiles'), False);
end;

procedure ProjectDefines(AProject: TTyProject;
  ACompilerOptions: TDOMElement);
var
  Declared: string;
  Cut: Integer;
  Piece, Rest: string;
begin
  Declared := ChildValue(ChildElement(ACompilerOptions, 'Other'),
    'CustomOptions');
  Rest := Declared;
  while Rest <> '' do
  begin
    Cut := Pos(' ', Rest);
    if Cut = 0 then
    begin
      Piece := Rest;
      Rest := '';
    end
    else
    begin
      Piece := Copy(Rest, 1, Cut - 1);
      Delete(Rest, 1, Cut);
    end;
    Piece := Trim(Piece);
    if Copy(Piece, 1, 2) <> '-d' then
      Continue;
    Piece := Copy(Piece, 3, Length(Piece) - 2);
    if Piece <> '' then
      AProject.AddDefine(Piece);
  end;
end;

class function TTyLpiProvider.TryOpen(const APath: string;
  out AProject: TTyProject; out AErrorReason: string): Boolean;
var
  CompilerOptions: TDOMElement;
  LpiFile: TTyLpiFile;
  ProjectOptions: TDOMElement;
  Root: string;
begin
  AProject := nil;
  AErrorReason := '';
  Result := False;
  LpiFile := TTyLpiFile.Create;
  try
    if not LpiFile.LoadFromFile(APath) then
    begin
      AErrorReason := LpiFile.ErrorReason;
      Exit(False);
    end;

    ProjectOptions := ChildElement(LpiFile.Document.DocumentElement,
      'ProjectOptions');
    if not Assigned(ProjectOptions) then
    begin
      AErrorReason := 'The project file has no ProjectOptions element: ' +
        LpiFile.Path;
      Exit(False);
    end;

    Root := ExcludeTrailingPathDelimiter(ExtractFilePath(LpiFile.Path));
    AProject := TTyProject.Create(LpiFile.Path, Root, LpiFile.OriginalBytes);
    AProject.SetTitle(ChildValue(ChildElement(ProjectOptions, 'General'),
      'Title'));
    ProjectUnits(AProject, ProjectOptions);
    ProjectBuildModes(AProject, ProjectOptions);
    ProjectPackages(AProject, ProjectOptions);
    CompilerOptions := ChildElement(LpiFile.Document.DocumentElement,
      'CompilerOptions');
    AProject.SetTargetPath(TargetPath(CompilerOptions, AProject.Root));
    ProjectSearchPaths(AProject, CompilerOptions);
    ProjectDefines(AProject, CompilerOptions);
  finally
    LpiFile.Free;
  end;
  Result := True;
end;

end.
