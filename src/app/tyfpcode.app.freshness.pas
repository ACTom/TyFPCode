unit tyfpcode.app.freshness;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tyfpcode.core.project, tyfpcode.core.workspacegraph;

function SourcesMark(AProject: TTyProject;
  AGraph: TTyWorkspaceGraph): string;

implementation

uses
  md5, tyfpcode.core.package, tyfpcode.lazarus.lpioptions;

const
  ProjectEnding = '.lpi';
  SourceEndings = '|.pas|.pp|.p|.inc|.lfm|.dfm|.lpr|.dpr|.lpi|.lpk|.rc|' +
    '.lrs|';

function StampOf(const AFound: TSearchRec): string;
begin
  {$IFDEF WINDOWS}
  Result := IntToStr(Int64(AFound.FindData.ftLastWriteTime));
  {$ELSE}
  Result := IntToStr(AFound.Time);
  {$ENDIF}
end;

function ProjectMark(const APath: string): string;
var
  Lines: TStringList;
begin
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(APath);
      Result := MD5Print(MD5String(WithoutRunParameters(Lines.Text)));
    except
      on E: EStreamError do
        Result := '';
    end;
  finally
    Lines.Free;
  end;
end;

procedure AddFolder(AMarks: TStringList; const AFolder: string);
var
  Folder: string;
  Found: TSearchRec;
begin
  Folder := IncludeTrailingPathDelimiter(ExpandFileName(AFolder));
  if AMarks.IndexOfName(Folder) >= 0 then
    Exit;
  AMarks.Add(Folder + '=');
  if FindFirst(Folder + '*', faAnyFile, Found) <> 0 then
    Exit;
  try
    repeat
      if (Found.Attr and faDirectory = 0) and (Pos('|' + LowerCase(
        ExtractFileExt(Found.Name)) + '|', SourceEndings) > 0) then
        if SameText(ExtractFileExt(Found.Name), ProjectEnding) then
          AMarks.Add(Folder + Found.Name + '=' +
            ProjectMark(Folder + Found.Name))
        else
          AMarks.Add(Folder + Found.Name + '=' + StampOf(Found) + ',' +
            IntToStr(Found.Size));
    until FindNext(Found) <> 0;
  finally
    FindClose(Found);
  end;
end;

function SourcesMark(AProject: TTyProject;
  AGraph: TTyWorkspaceGraph): string;
var
  Index, Place: Integer;
  Marks, Packages: TStringList;
  Package: TTyPackage;
begin
  Result := '';
  if not Assigned(AProject) then
    Exit;
  Marks := TStringList.Create;
  Packages := TStringList.Create;
  try
    AddFolder(Marks, AProject.Root);
    for Index := 0 to AProject.UnitCount - 1 do
      AddFolder(Marks, ExtractFileDir(AProject.Units[Index].Path));
    for Index := 0 to AProject.UnitPathCount - 1 do
      if Pos('$(', AProject.UnitPaths[Index]) = 0 then
        AddFolder(Marks, AProject.UnitPaths[Index]);
    for Index := 0 to AProject.PackageCount - 1 do
      Packages.Add(AProject.Packages[Index]);
    Place := 0;
    while Assigned(AGraph) and (Place < Packages.Count) do
    begin
      Package := AGraph.FindPackage(Packages[Place]);
      if Assigned(Package) then
      begin
        AddFolder(Marks, Package.Root);
        for Index := 0 to Package.FileCount - 1 do
          AddFolder(Marks, ExtractFileDir(Package.Files[Index].Path));
        for Index := 0 to Package.RequiredCount - 1 do
          if Packages.IndexOf(Package.Required[Index]) < 0 then
            Packages.Add(Package.Required[Index]);
      end;
      Inc(Place);
    end;
    Marks.Sort;
    Result := MD5Print(MD5String(Marks.Text));
  finally
    Packages.Free;
    Marks.Free;
  end;
end;

end.
