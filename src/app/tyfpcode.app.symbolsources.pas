unit tyfpcode.app.symbolsources;

{$mode objfpc}{$H+}

interface

uses
  tyfpcode.core.project, tyfpcode.core.workspacegraph,
  tyfpcode.lang.context, tyfpcode.lang.protocol, tyfpcode.lang.symbolindex;

function WorkspaceSources(AProject: TTyProject; AGraph: TTyWorkspaceGraph;
  const ALoneFolder: string): TTyUnitSources;
function LibrarySources(const AContext: TTyAnalysisContext;
  const ACompilerUnits: TTyLangItems): TTyUnitSources;
function SourcesKey(const ASources: TTyUnitSources): string;
function MissingIdentifier(const AMessage: string): string;
function ShortSourcePath(const APath: string;
  const AContext: TTyAnalysisContext): string;

implementation

uses
  SysUtils, tyfpcode.core.package, tyfpcode.lang.contextbuilder;

const
  NotFoundText = 'Identifier not found "';

procedure Append(var ASources: TTyUnitSources; const AFolder, AFiles,
  AIncludes: string);
begin
  if (AFolder = '') and (AFiles = '') then
    Exit;
  SetLength(ASources, Length(ASources) + 1);
  ASources[High(ASources)] := UnitSource(AFolder, AFiles, AIncludes);
end;

function Joined(const ALeft, ARight: string): string;
begin
  if ALeft = '' then
    Exit(ARight);
  Result := ALeft + AnalysisContextPathSeparator + ARight;
end;

procedure AppendProject(var ASources: TTyUnitSources; AProject: TTyProject);
var
  Files, Includes: string;
  Index: Integer;
begin
  Files := '';
  Includes := AProject.Root;
  for Index := 0 to AProject.IncludePathCount - 1 do
    Includes := Joined(Includes, AProject.IncludePaths[Index]);
  for Index := 0 to AProject.UnitCount - 1 do
    if AProject.Units[Index].FileExists and
      IsPascalSourcePath(AProject.Units[Index].Path) and
      not SameText(ExtractFileExt(AProject.Units[Index].Path), '.inc') then
      Files := Joined(Files, AProject.Units[Index].Path);
  Append(ASources, '', Files, Includes);
  Append(ASources, AProject.Root, '', Includes);
  for Index := 0 to AProject.UnitPathCount - 1 do
    Append(ASources, AProject.UnitPaths[Index], '', Includes);
end;

procedure AppendPackage(var ASources: TTyUnitSources; APackage: TTyPackage);
var
  Files, Includes: string;
  Index: Integer;
begin
  Files := '';
  Includes := APackage.Root;
  for Index := 0 to APackage.IncludePathCount - 1 do
    Includes := Joined(Includes, APackage.IncludePaths[Index]);
  for Index := 0 to APackage.FileCount - 1 do
    if IsPascalSourcePath(APackage.Files[Index].Path) and
      not SameText(ExtractFileExt(APackage.Files[Index].Path), '.inc') then
      Files := Joined(Files, APackage.Files[Index].Path);
  Append(ASources, '', Files, Includes);
  for Index := 0 to APackage.UnitPathCount - 1 do
    Append(ASources, APackage.UnitPaths[Index], '', Includes);
end;

function WorkspaceSources(AProject: TTyProject; AGraph: TTyWorkspaceGraph;
  const ALoneFolder: string): TTyUnitSources;
var
  Index: Integer;
begin
  Result := nil;
  if Assigned(AProject) then
    AppendProject(Result, AProject);
  if Assigned(AGraph) then
  begin
    for Index := 0 to AGraph.ProjectCount - 1 do
      if AGraph.Projects[Index] <> AProject then
        AppendProject(Result, AGraph.Projects[Index]);
    for Index := 0 to AGraph.PackageCount - 1 do
      AppendPackage(Result, AGraph.Packages[Index]);
  end;
  Append(Result, ALoneFolder, '', ALoneFolder);
end;

function LibrarySources(const AContext: TTyAnalysisContext;
  const ACompilerUnits: TTyLangItems): TTyUnitSources;
var
  Folder: string;
  Item: TTyLangItem;
begin
  Result := nil;
  for Item in ACompilerUnits do
    Append(Result, Item.Path, Item.Text, Item.Detail);
  for Folder in AContext.UnitPaths.Split([AnalysisContextPathSeparator],
    TStringSplitOptions.ExcludeEmpty) do
    Append(Result, Folder, '', AContext.IncludePaths);
end;

function SourcesKey(const ASources: TTyUnitSources): string;
var
  Source: TTyUnitSource;
begin
  Result := '';
  for Source in ASources do
    Result := Result + Source.Folder + '|' + Source.Files + '|' +
      Source.Includes + #10;
end;

function ShortSourcePath(const APath: string;
  const AContext: TTyAnalysisContext): string;
var
  Folder: string;
begin
  for Folder in TStringArray.Create(AContext.ProjectRoot,
    AContext.FpcSourceDirectory, AContext.LazarusDirectory) do
    if (Folder <> '') and SameText(Copy(APath, 1, Length(
      IncludeTrailingPathDelimiter(Folder))),
      IncludeTrailingPathDelimiter(Folder)) then
      Exit(Copy(APath, Length(IncludeTrailingPathDelimiter(Folder)) + 1,
        MaxInt));
  Result := APath;
end;

function MissingIdentifier(const AMessage: string): string;
var
  Start: Integer;
begin
  Result := '';
  Start := Pos(NotFoundText, AMessage);
  if Start = 0 then
    Exit;
  Result := Copy(AMessage, Start + Length(NotFoundText), MaxInt);
  Result := Copy(Result, 1, Pos('"', Result) - 1);
  if not IsValidIdent(Result) then
    Result := '';
end;

end.
