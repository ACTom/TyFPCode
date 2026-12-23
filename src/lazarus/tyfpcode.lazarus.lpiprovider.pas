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
  laz2_DOM, tyfpcode.core.options, tyfpcode.lazarus.lpibook,
  tyfpcode.lazarus.lpifile, tyfpcode.lazarus.lpioptions;

const
  ProjectPathMacro = '$(ProjPath)';
  RunElement = '<RunParams';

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

function DeclaresCount(AElement: TDOMElement): Boolean;
begin
  Result := Assigned(AElement) and AElement.hasAttribute('Count');
end;

function NameIsListItem(const ANodeName, APrefix: string): Boolean;
var
  Position: Integer;
begin
  Result := False;
  if Length(ANodeName) < Length(APrefix) then
    Exit;
  if Copy(ANodeName, 1, Length(APrefix)) <> APrefix then
    Exit;
  for Position := Length(APrefix) + 1 to Length(ANodeName) do
    if not (ANodeName[Position] in ['0'..'9']) then
      Exit;
  Result := True;
end;

function ListItemAt(AContainer: TDOMElement; const APrefix: string;
  AOrdinal: Integer): TDOMElement;
var
  Node: TDOMNode;
  Seen: Integer;
begin
  Result := nil;
  if not Assigned(AContainer) then
    Exit;
  Seen := 0;
  Node := AContainer.FirstChild;
  while Assigned(Node) do
  begin
    if (Node.NodeType = ELEMENT_NODE) and
      NameIsListItem(Node.NodeName, APrefix) then
    begin
      if Seen = AOrdinal then
        Exit(TDOMElement(Node));
      Inc(Seen);
    end;
    Node := Node.NextSibling;
  end;
end;

function ListItemCount(AContainer: TDOMElement;
  const APrefix: string): Integer;
var
  Node: TDOMNode;
begin
  if DeclaresCount(AContainer) then
    Exit(DeclaredCount(AContainer));
  Result := 0;
  if not Assigned(AContainer) then
    Exit;
  Node := AContainer.FirstChild;
  while Assigned(Node) do
  begin
    if (Node.NodeType = ELEMENT_NODE) and
      NameIsListItem(Node.NodeName, APrefix) then
      Inc(Result);
    Node := Node.NextSibling;
  end;
end;

function ListItem(AContainer: TDOMElement; const APrefix: string;
  AOrdinal, AFirstDeclaredIndex: Integer): TDOMElement;
begin
  if DeclaresCount(AContainer) then
    Result := ChildElement(AContainer,
      APrefix + IntToStr(AOrdinal + AFirstDeclaredIndex))
  else
    Result := ListItemAt(AContainer, APrefix, AOrdinal);
end;

function ResolvedAgainst(const ARoot, ADeclared: string): string;
begin
  if ExtractFileDrive(SetDirSeparators(ADeclared)) <> '' then
    Exit(ExpandFileName(SetDirSeparators(ADeclared)));
  Result := ExpandFileName(IncludeTrailingPathDelimiter(ARoot) +
    SetDirSeparators(ADeclared));
end;

function DeclaredPath(AParent: TDOMNode; const AName,
  ARoot: string): string;
var
  Declared: string;
begin
  Result := '';
  Declared := ChildValue(AParent, AName);
  if SameText(Copy(Declared, 1, Length(ProjectPathMacro)),
    ProjectPathMacro) then
    Delete(Declared, 1, Length(ProjectPathMacro));
  if Declared = '' then
    Exit;
  Result := ResolvedAgainst(ARoot, Declared);
end;

function OutputOf(ACompilerOptions: TDOMElement;
  const ARoot: string): TTyProjectOutput;
var
  Generation, Target: TDOMElement;
begin
  Generation := ChildElement(ACompilerOptions, 'CodeGeneration');
  Target := ChildElement(ACompilerOptions, 'Target');
  Result.TargetPath := DeclaredPath(Target, 'Filename', ARoot);
  Result.UnitFolder := DeclaredPath(ChildElement(ACompilerOptions,
    'SearchPaths'), 'UnitOutputDirectory', ARoot);
  Result.KeepsName := SameText(AttributeText(ChildElement(Target,
    'Filename'), 'ApplyConventions'), 'False');
  Result.IsLibrary := SameText(ChildValue(ChildElement(ChildElement(
    ACompilerOptions, 'Linking'), 'Options'), 'ExecutableType'),
    'Library');
  Result.Cpu := ChildValue(Generation, 'TargetCPU');
  Result.Os := ChildValue(Generation, 'TargetOS');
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
  for Index := 0 to ListItemCount(Container, 'Unit') - 1 do
  begin
    UnitElement := ListItem(Container, 'Unit', Index, 0);
    if not Assigned(UnitElement) then
      Continue;
    Declared := ChildValue(UnitElement, 'Filename');
    if Declared = '' then
      Continue;
    Resolved := ResolvedAgainst(AProject.Root, Declared);
    AProject.AddUnit(Resolved, ChildValue(UnitElement, 'UnitName'),
      FileExists(Resolved), ChildValue(UnitElement, 'ComponentName'),
      ChildValue(UnitElement, 'ResourceBaseClass'));
  end;
end;

function DefinesOf(ACompilerOptions: TDOMElement): TStringArray;
var
  Piece: string;
begin
  Result := nil;
  for Piece in ChildValue(ChildElement(ACompilerOptions, 'Other'),
    'CustomOptions').Split([' ', #9, #10, #13],
    TStringSplitOptions.ExcludeEmpty) do
    if (Copy(Piece, 1, 2) = '-d') and (Length(Piece) > 2) then
      Result := Concat(Result, [Copy(Piece, 3, MaxInt)]);
end;

procedure ProjectBuildModes(AProject: TTyProject;
  AProjectOptions: TDOMElement);
var
  Container: TDOMElement;
  Index: Integer;
  ModeElement, Options: TDOMElement;
begin
  Container := ChildElement(AProjectOptions, 'BuildModes');
  for Index := 0 to ListItemCount(Container, 'Item') - 1 do
  begin
    ModeElement := ListItem(Container, 'Item', Index, 1);
    if not Assigned(ModeElement) then
      Continue;
    Options := ChildElement(ModeElement, 'CompilerOptions');
    AProject.AddBuildMode(AttributeText(ModeElement, 'Name'),
      AttributeText(ModeElement, 'Default') = 'True');
    if Assigned(Options) then
      AProject.SetModeOptions(DefinesOf(Options),
        OutputOf(Options, AProject.Root));
  end;
end;

procedure ProjectPackages(AProject: TTyProject; AProjectOptions: TDOMElement);
var
  Container: TDOMElement;
  DefaultPath: string;
  Index: Integer;
  ItemElement: TDOMElement;
  PackageName: string;
begin
  Container := ChildElement(AProjectOptions, 'RequiredPackages');
  for Index := 0 to ListItemCount(Container, 'Item') - 1 do
  begin
    ItemElement := ListItem(Container, 'Item', Index, 1);
    PackageName := ChildValue(ItemElement, 'PackageName');
    if PackageName = '' then
      Continue;
    DefaultPath := ChildValue(ItemElement, 'DefaultFilename');
    if DefaultPath <> '' then
      DefaultPath := ResolvedAgainst(AProject.Root, DefaultPath);
    AProject.AddPackage(PackageName, DefaultPath);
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
  Name: string;
begin
  for Name in DefinesOf(ACompilerOptions) do
    AProject.AddDefine(Name);
end;

procedure ProjectRun(AProject: TTyProject; const AText: string);
var
  Run: TTyProjectRun;
  Values: TStringArray;
begin
  if Pos(RunElement, AText) = 0 then
    Exit;
  Values := LpiValues(AText, [OptParameters, OptWorkingFolder,
    OptHostProgram, OptEnvironment]);
  Run.Parameters := Values[0];
  Run.WorkingFolder := Values[1];
  Run.HostProgram := Values[2];
  Run.Environment := SplitOptionList(Values[3]);
  AProject.SetRun(Run);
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
    AProject.SetOutput(OutputOf(CompilerOptions, AProject.Root));
    ProjectSearchPaths(AProject, CompilerOptions);
    ProjectDefines(AProject, CompilerOptions);
    ProjectRun(AProject, string(LpiFile.OriginalBytes));
  finally
    LpiFile.Free;
  end;
  Result := True;
end;

end.
